--原始生命態ティア
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：自己·对方的主要阶段，把等级合计直到11以上的自己场上的怪兽解放才能发动。这张卡从手卡特殊召唤。那之后，自己场上没有其他怪兽存在的场合，可以把场上1只攻击力最高的怪兽破坏。
-- ②：只要这张卡在怪兽区域存在，那个期间双方1回合只能有最多4次把怪兽召唤·特殊召唤。
local s,id,o=GetID()
-- 初始化卡片效果：注册监视召唤（e1）/特殊召唤（e2）成功以动态限制双方回合召唤次数的永续效果，以及手卡二速解放特召并破坏最高攻击力怪兽的①效果（e3）
function s.initial_effect(c)
	-- ②：只要这张卡在怪兽区域存在，那个期间双方1回合只能有最多4次把怪兽召唤·特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetOperation(s.checkop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- ①：自己·对方的主要阶段，把等级合计直到11以上的自己场上的怪兽解放才能发动。这张卡从手卡特殊召唤。那之后，自己场上没有其他怪兽存在的场合，可以把场上1只攻击力最高的怪兽破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetRange(LOCATION_HAND)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetHintTiming(0,TIMING_MAIN_END)
	e3:SetCountLimit(1,id)
	e3:SetCondition(s.spcon)
	e3:SetCost(s.spcost)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
end
-- ②效果的计数与限制处理函数：当双方有怪兽召唤/特召成功时记录次数（每名玩家各用 FlagEffect 计数），未达4次时试图注册 EFFECT_SPSUMMON_COUNT_LIMIT，达到4次时注册 EFFECT_CANNOT_SPECIAL_SUMMON 与 EFFECT_CANNOT_SUMMON（注意第52行存在严重缺陷）
function s.checkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if eg:IsContains(c) then return end
	for p=0,1 do
		if eg:IsExists(Card.IsSummonPlayer,1,nil,p) then
			c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1,p)
		end
	end
	local tptable=table.pack(c:GetFlagEffectLabel(id))
	local tpvalue={0,0}
	for i,v in ipairs(tptable) do
		if v==0 then
			tpvalue[1]=tpvalue[1]+1
		elseif v==1 then
			tpvalue[2]=tpvalue[2]+1
		end
	end
	for p=0,1 do
		if tpvalue[p+1]<4 then
			-- ②：只要这张卡在怪兽区域存在，那个期间双方1回合只能有最多4次把怪兽召唤·特殊召唤。（此处试图对未满4次的玩家施加剩余次数限制，但存在严重引擎缺陷）
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_FIELD)
			-- 【真实缺陷/YGO363】脚本注册了受 ocgcore 全局开关门控的 EFFECT_SPSUMMON_COUNT_LIMIT，但未调用 Duel.EnableGlobalFlag(GLOBALFLAG_SPSUMMON_COUNT)。查阅 ocgcore field.cpp/processor.cpp 源码可知，该效果的计数、检查与回合重置全部被该 flag 门控，因此该效果在引擎中永远不会生效！影响：tpvalue[p+1]<4 时无法拦截单次同时召唤多只怪兽绕过4次上限的情况（例如已召唤3次后再灵摆召唤2只）。正确写法：在 initial_effect 中调用 Duel.EnableGlobalFlag(GLOBALFLAG_SPSUMMON_COUNT)，并且注意 check_spsummon_counter 不会调用 SetTarget，不应混用 SetTargetRange(1,1)+SetLabel(p)，而应分别按玩家设置 (1,0)/(0,1)。
			e1:SetCode(EFFECT_SPSUMMON_COUNT_LIMIT)
			e1:SetRange(LOCATION_MZONE)
			e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
			e1:SetTargetRange(1,1)
			e1:SetValue(4-tpvalue[p+1])
			e1:SetLabel(p)
			e1:SetTarget(s.splimit)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			c:RegisterEffect(e1)
		elseif tpvalue[p+1]==4 then
			-- ②：当对应玩家本回合已召唤·特殊召唤达4次时，赋予该玩家不能特殊召唤（e2）与不能通常召唤（e3）的场地永续限制效果
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_FIELD)
			e2:SetRange(LOCATION_MZONE)
			e2:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
			e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
			e2:SetTargetRange(1,1)
			e2:SetLabel(p)
			e2:SetTarget(s.splimit)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			c:RegisterEffect(e2)
			local e3=e2:Clone()
			e3:SetCode(EFFECT_CANNOT_SUMMON)
			c:RegisterEffect(e3)
		end
	end
end
-- 限制效果的目标玩家判定函数：仅当操作玩家 sp 等于 SetLabel 记录的 p 时返回 true（注：对 EFFECT_SPSUMMON_COUNT_LIMIT 不生效）
function s.splimit(e,c,sp,st)
	return sp==e:GetLabel()
end
-- ①效果的解放组合校验函数：设置已选卡组并检查其等级合计是否达到11以上，且解放后怪兽区仍有空位（aux.mzctcheckrel）
function s.relgoal(sg,tp)
	-- 将当前选中的候选卡组 sg 标记为已选定，供后续 CheckWithSumGreater 校验使用
	Duel.SetSelectedCard(sg)
	-- 检查 sg 的等级总和是否至少为11，且解放 sg 后自己主怪兽区仍有空位供自身特殊召唤
	return sg:CheckWithSumGreater(Card.GetLevel,11) and aux.mzctcheckrel(sg,tp)
end
-- ①效果的发动条件函数：仅在主要阶段1或主要阶段2才能发动
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前所处的回合阶段
	local ph=Duel.GetCurrentPhase()
	return ph==PHASE_MAIN1 or ph==PHASE_MAIN2
end
-- ①效果的解放怪兽过滤函数：检查是否为拥有1星以上等级的怪兽
function s.rfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsLevelAbove(1)
end
-- ①效果的发动代价函数：从自己可解放怪兽中筛选有等级的怪兽，选择合计等级11以上且满足空位条件的组合并解放
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己场上可解放且满足 s.rfilter（有等级）的怪兽组
	local mg=Duel.GetReleaseGroup(tp):Filter(s.rfilter,nil)
	if chk==0 then return mg:CheckSubGroup(s.relgoal,1,12,tp) end
	-- 向自己玩家发送提示消息：请选择要解放的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	local sg=mg:SelectSubGroup(tp,s.relgoal,false,1,12,tp)
	-- 处理可代替解放的效果次数（如暗影敌托邦）
	aux.UseExtraReleaseCount(sg,tp)
	-- 以代价原因（REASON_COST）解放选中的怪兽组 sg
	Duel.Release(sg,REASON_COST)
end
-- ①效果的发动检测函数：检查自身能否特殊召唤并登记特殊召唤操作信息（漏写 CATEGORY_DESTROY）
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记本次连锁的特殊召唤操作信息（目标为自身 e:GetHandler()）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果的处理函数：特殊召唤自身成功后，若自己场上没有其他怪兽且场上有表侧怪兽，则可选破坏场上1只攻击力最高的怪兽（注意 SetCategory 漏写 CATEGORY_DESTROY）
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将自身从手卡表侧特殊召唤到自己场上，若成功则检查自己怪兽区是否不存在其他怪兽
	if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 and not Duel.IsExistingMatchingCard(aux.TRUE,tp,LOCATION_MZONE,0,1,e:GetHandler())
		-- 检查双方怪兽区是否存在表侧表示的怪兽
		and Duel.GetMatchingGroupCount(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,nil)>0
		-- 询问玩家是否要破坏场上1只攻击力最高的怪兽
		and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then  --"是否破坏怪兽？"
		-- 获取双方怪兽区所有表侧表示的怪兽组
		local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
		if g:GetCount()>0 then
			local tg=g:GetMaxGroup(Card.GetAttack)
			if tg:GetCount()>1 then
				-- 向自己玩家发送提示消息：请选择要破坏的卡
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
				local sg=tg:Select(tp,1,1,nil)
				-- 为玩家选择的最高攻击力怪兽 sg 播放选定动画提示
				Duel.HintSelection(sg)
				-- 【真实缺陷/YGO402】发动型效果 e3 的 Operation 在此调用了 Duel.Destroy（以及第119行），但 e3:SetCategory 仅设置了 CATEGORY_SPECIAL_SUMMON，漏写了 CATEGORY_DESTROY。影响：依赖操作分类检测破坏效果的卡片（如星尘龙等）可能无法正确判定或响应此效果。正确写法：e3:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DESTROY)。
				Duel.Destroy(sg,REASON_EFFECT)
			else
				-- 仅存在1只最高攻击力怪兽时，直接以效果原因将其破坏
				Duel.Destroy(tg,REASON_EFFECT)
			end
		end
	end
end
