--無垢なる血盟 ドゥームズ
local s,id,o=GetID()
-- 初始化卡片效果，设置连接召唤手续与苏生限制，并注册①②③效果（含②效果的二速变体）
function s.initial_effect(c)
	-- 注册连接召唤手续，需要恰好2只怪兽作为连接素材且素材组满足s.lcheck条件
	aux.AddLinkProcedure(c,nil,2,2,s.lcheck)
	c:EnableReviveLimit()
	-- ①：只要这张卡在怪兽区域存在，自己场上连接状态的怪兽被战斗破坏的场合，不送去墓地而除外（这张卡自身已被判定战斗破坏时除外）。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_BATTLE_DESTROY_REDIRECT)
	e1:SetValue(LOCATION_REMOVED)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(s.immtg)
	c:RegisterEffect(e1)
	-- ②：1回合1次，自己主要阶段才能发动（受特定效果影响的场合在对方回合也能发动）。选自己场上1张卡破坏或除外。那之后，可以从自己·对方的墓地选最多2张卡回到卡组。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_REMOVE+CATEGORY_DESTROY+CATEGORY_GRAVE_ACTION+CATEGORY_TODECK)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.tdcon1)
	e2:SetTarget(s.tdtg)
	e2:SetOperation(s.tdop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e3:SetCondition(s.tdcon2)
	c:RegisterEffect(e3)
	-- ③：把墓地的这张卡除外才能发动。从手卡把1只「终刻」怪兽特殊召唤。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_GRAVE)
	e4:SetCountLimit(1,id+o)
	-- 设置③效果的发动代价为将墓地的这张卡自身表侧除外
	e4:SetCost(aux.bfgcost)
	e4:SetTarget(s.sptg)
	e4:SetOperation(s.spop)
	c:RegisterEffect(e4)
end
-- 连接素材过滤函数，检查怪兽是否属于「终刻」（0x1d2）或0x1e6字段
function s.lfilter(c)
	return c:IsLinkSetCard(0x1d2,0x1e6)
end
-- 连接素材组校验函数，要求2只连接素材中至少包含1只符合s.lfilter条件的怪兽
function s.lcheck(g)
	return g:IsExists(s.lfilter,1,nil)
end
-- ①效果适用对象过滤函数，限定为处于连接状态的自己怪兽且自身未处于战斗破坏判定状态
function s.immtg(e,c)
	return c:IsLinkState() and not e:GetHandler():IsStatus(STATUS_BATTLE_RESULT)
end
-- ②效果一速版发动条件函数，检查这张卡未受到可二速化效果（37279096）的影响
function s.tdcon1(e,tp,eg,ep,ev,re,r,rp)
	-- 判定当前未受到卡号37279096赋予的二速化效果影响
	return not aux.IsCanBeQuickEffect(e:GetHandler(),tp,37279096)
end
-- ②效果二速版发动条件函数，检查这张卡正受到可二速化效果（37279096）的影响
function s.tdcon2(e,tp,eg,ep,ev,re,r,rp)
	-- 判定当前已受到卡号37279096赋予的二速化效果影响，可作为诱发即时效果发动
	return aux.IsCanBeQuickEffect(e:GetHandler(),tp,37279096)
end
-- ②效果发动检查函数，确认自己场上存在至少1张可操作的卡
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己场上是否存在至少1张卡
	if chk==0 then return Duel.IsExistingMatchingCard(aux.TRUE,tp,LOCATION_ONFIELD,0,1,nil) end
end
-- ②效果处理函数，选自己场上1张卡破坏或除外，若成功离场则可继续选双方墓地最多2张卡返回卡组
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家tp选择要进行破坏或除外操作的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)  --"请选择要操作的卡"
	-- 从自己场上选择1张卡
	local g=Duel.SelectMatchingCard(tp,aux.TRUE,tp,LOCATION_ONFIELD,0,1,1,nil)
	if g:GetCount()>0 then
		local tc=g:GetFirst()
		local res=false
		-- 为选中的卡g显示选定提示动画
		Duel.HintSelection(g)
		-- 若该卡不能除外，或玩家选择不除外（即选择破坏），则进入破坏分支
		if tc and (not tc:IsAbleToRemove() or not Duel.SelectYesNo(tp,aux.Stringid(id,3))) then
			-- 以效果原因破坏选中的卡tc并记录是否破坏成功
			res=Duel.Destroy(tc,REASON_EFFECT)>0
		elseif tc:IsAbleToRemove() then
			-- 将卡tc表侧除外，并确认操作成功且卡已进入除外区（或为衍生物）
			res=Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)>0 and (tc:IsLocation(LOCATION_REMOVED) or tc:IsType(TYPE_TOKEN))
		end
		-- 获取双方墓地中不受王家长眠之谷影响且能够返回卡组的全部卡片
		local dg=Duel.GetMatchingGroup(aux.NecroValleyFilter(Card.IsAbleToDeck),tp,LOCATION_GRAVE,LOCATION_GRAVE,nil)
		-- 若前面的破坏或除外成功、墓地有可回卡组的卡且玩家选择执行后续效果，则继续处理
		if res and dg:GetCount()~=0 and Duel.SelectYesNo(tp,aux.Stringid(id,4)) then
			-- 插入处理间隔，使破坏/除外与后续返回卡组视为不同时处理
			Duel.BreakEffect()
			-- 提示玩家tp选择要返回卡组的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
			local sg=dg:Select(tp,1,2,nil)
			-- 为选中的墓地卡片组sg显示选定提示动画
			Duel.HintSelection(sg)
			-- 将选中的卡以效果原因返回持有者卡组并洗切
			Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
		end
	end
end
-- ③效果特召过滤函数，筛选手卡中属于「终刻」字段且可以正常特殊召唤的怪兽
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x1d2) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ③效果发动检查函数，确认自己怪兽区有空位且手卡有可特召的「终刻」怪兽
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否有至少1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查手卡是否存在至少1只满足条件的「终刻」怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp) end
	-- 登记从自己手卡特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- ③效果处理函数，检查怪兽区空位后从手卡选择1只「终刻」怪兽表侧特殊召唤
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 效果处理时再次确认怪兽区有空位，若无空位则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 提示玩家tp选择要特殊召唤的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己手卡选择1只满足条件的「终刻」怪兽
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
