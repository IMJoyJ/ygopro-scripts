--花札衛－芒に月－
-- 效果：
-- 这张卡不能通常召唤。把「花札卫-芒上月-」以外的自己场上1只8星「花札卫」怪兽解放的场合可以特殊召唤。
-- ①：这张卡特殊召唤成功的场合发动。自己从卡组抽1张，给双方确认。那是「花札卫」怪兽的场合，可以把那只怪兽特殊召唤。不是的场合，那张卡送去墓地。
-- ②：1回合1次，这张卡战斗破坏对方怪兽时才能发动。自己从卡组抽1张。
function c43413875.initial_effect(c)
	c:EnableReviveLimit()
	-- 这张卡不能通常召唤。把「花札卫-芒上月-」以外的自己场上1只8星「花札卫」怪兽解放的场合可以特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetRange(LOCATION_HAND)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetCondition(c43413875.hspcon)
	e1:SetTarget(c43413875.hsptg)
	e1:SetOperation(c43413875.hspop)
	c:RegisterEffect(e1)
	-- ①：这张卡特殊召唤成功的场合发动。自己从卡组抽1张，给双方确认。那是「花札卫」怪兽的场合，可以把那只怪兽特殊召唤。不是的场合，那张卡送去墓地。（【脚本缺陷】e2:SetCategory仅包含CATEGORY_DRAW+CATEGORY_SPECIAL_SUMMON，漏掉了CATEGORY_TOGRAVE）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(43413875,0))  --"抽1张卡并给双方确认"
	e2:SetCategory(CATEGORY_DRAW+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetTarget(c43413875.target)
	e2:SetOperation(c43413875.operation)
	c:RegisterEffect(e2)
	-- ②：1回合1次，这张卡战斗破坏对方怪兽时才能发动。自己从卡组抽1张。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_DRAW)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_BATTLE_DESTROYING)
	e3:SetCountLimit(1)
	-- 设置发动条件为aux.bdocon：自身与本次战斗有关且对方怪兽被战斗破坏
	e3:SetCondition(aux.bdocon)
	e3:SetTarget(c43413875.drtg)
	e3:SetOperation(c43413875.drop)
	c:RegisterEffect(e3)
end
-- 过滤作为特殊召唤手续解放材料的怪兽：己方控制或表侧表示、属于「花札卫」（0xe6）字段、等级8、非同名卡（43413875），且解放后自己怪兽区有空位
function c43413875.hspfilter(c,tp)
	return c:IsSetCard(0xe6) and c:IsLevel(8) and not c:IsCode(43413875)
		-- 检查解放该怪兽后自己怪兽区仍有至少1个空位，且该卡由自己控制或为表侧表示
		and Duel.GetMZoneCount(tp,c)>0 and (c:IsControler(tp) or c:IsFaceup())
end
-- 检查特殊召唤手续是否满足：检查自己场上是否存在1只符合hspfilter的可解放怪兽
function c43413875.hspcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查以特殊召唤为原因（REASON_SPSUMMON）可解放的怪兽中是否存在至少1只满足hspfilter的卡（此处use_hand参数为false，仅限场上）
	return Duel.CheckReleaseGroupEx(tp,c43413875.hspfilter,1,REASON_SPSUMMON,false,nil,tp)
end
-- 选择特殊召唤手续解放的怪兽，并将其保存到e的LabelObject中供hspop使用
function c43413875.hsptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取自己场上以特殊召唤为原因的可解放卡片组并按hspfilter过滤
	local g=Duel.GetReleaseGroup(tp,false,REASON_SPSUMMON):Filter(c43413875.hspfilter,nil,tp)
	-- 提示玩家tp选择要解放的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	local tc=g:SelectUnselect(nil,tp,false,true,1,1)
	if tc then
		e:SetLabelObject(tc)
		return true
	else return false end
end
-- 执行特殊召唤手续的解放操作
function c43413875.hspop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	-- 以特殊召唤为原因（REASON_SPSUMMON）将被选怪兽解放
	Duel.Release(g,REASON_SPSUMMON)
end
-- ①效果目标函数：必发效果始终返回true，设置抽卡玩家为tp、数量为1并登记抽卡操作信息
function c43413875.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置当前连锁的目标玩家为tp
	Duel.SetTargetPlayer(tp)
	-- 设置当前连锁的目标参数为1（抽1张）
	Duel.SetTargetParam(1)
	-- 设置当前连锁的抽卡操作信息：tp抽1张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- ①效果处理函数：抽1张卡并给双方确认，若为「花札卫」怪兽且可特殊召唤则可选择特殊召唤，否则送去墓地，最后洗切手卡
function c43413875.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息获取目标玩家p和抽卡数量d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家p以效果原因抽d张卡，并判断实际抽卡数量是否不为0
	if Duel.Draw(p,d,REASON_EFFECT)~=0 then
		-- 从上一次操作影响的卡片组中获取抽到的那张卡tc
		local tc=Duel.GetOperatedGroup():GetFirst()
		-- 将该卡向对方（1-tp）公开确认
		Duel.ConfirmCards(1-tp,tc)
		-- 中断效果处理，使抽卡确认与后续特殊召唤或送墓视为不同时处理
		Duel.BreakEffect()
		if tc:IsType(TYPE_MONSTER) and tc:IsSetCard(0xe6) then
			if tc:IsCanBeSpecialSummoned(e,0,tp,false,false)
				-- 检查自己主要怪兽区是否存在空位
				and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
				-- 询问玩家tp是否将该「花札卫」怪兽特殊召唤
				and Duel.SelectYesNo(tp,aux.Stringid(43413875,1)) then  --"是否特殊召唤？"
				-- 将抽到的「花札卫」怪兽以表侧表示特殊召唤到自己场上
				Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
			end
		else
			-- 以效果原因将抽到的非「花札卫」怪兽卡送去墓地。【真实脚本缺陷 YGO402】e2:SetCategory仅设置了CATEGORY_DRAW+CATEGORY_SPECIAL_SUMMON，未包含CATEGORY_TOGRAVE；抽到非「花札卫」怪兽时必定执行送墓，漏写会导致依赖SetCategory检测送墓分类的效果无法正确识别。正确思路：将e2:SetCategory改为CATEGORY_DRAW+CATEGORY_SPECIAL_SUMMON+CATEGORY_TOGRAVE。
			Duel.SendtoGrave(tc,REASON_EFFECT)
		end
		-- 洗切玩家tp的手卡
		Duel.ShuffleHand(tp)
	end
end
-- ②效果目标函数：检查tp能否抽1张卡，设置目标玩家与参数并登记抽卡操作信息
function c43413875.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认玩家tp可以效果抽1张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- 设置当前连锁的目标玩家为tp
	Duel.SetTargetPlayer(tp)
	-- 设置当前连锁的目标参数为1（抽1张）
	Duel.SetTargetParam(1)
	-- 设置当前连锁的抽卡操作信息：tp抽1张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- ②效果处理函数：从连锁信息读取玩家和数量并执行抽卡
function c43413875.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息获取目标玩家p和抽卡数量d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家p以效果原因抽d张卡
	Duel.Draw(p,d,REASON_EFFECT)
end
