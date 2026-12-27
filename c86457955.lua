--Angelechy Opposition
-- 效果：
-- 从额外卡组选同名卡不在自己魔法与陷阱区域存在的2只「具象天使」怪兽，那之内的1只在对方的主要怪兽区域特殊召唤，另1只当作永续魔法卡使用在自己的魔法与陷阱区域表侧表示放置。
-- 可以把墓地的这张卡除外；让「具象天使的对峙格位」以外的自己墓地·除外状态最多5张「具象天使」卡回到卡组。
-- 这张卡发动的回合，自己不是光·暗属性同调怪兽不能从额外卡组特殊召唤。「具象天使的对峙格位」在1回合只能发动1张。
local s,id,o=GetID()
-- 注册卡片的发动效果①、墓地除外回收效果②以及特殊召唤活动计数器
function s.initial_effect(c)
	-- 从额外卡组选同名卡不在自己魔法与陷阱区域存在的2只「具象天使」怪兽，那之内的1只在对方的主要怪兽区域特殊召唤，另1只当作永续魔法卡使用在自己的魔法与陷阱区域表侧表示放置。「具象天使的对峙格位」在1回合只能发动1张。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- 可以把墓地的这张卡除外；让「具象天使的对峙格位」以外的自己墓地·除外状态最多5张「具象天使」卡回到卡组。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"回收"
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_GRAVE_ACTION)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	-- ②效果的发动代价：使用通用函数 aux.bfgcost 将墓地的这张卡表侧除外
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.tdtg)
	e2:SetOperation(s.tdop)
	c:RegisterEffect(e2)
	-- 注册自定义活动计数器，记录本回合己方是否进行过不符合誓约限制的特殊召唤
	Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,s.counterfilter)
end
-- 计数器过滤函数：允许非额外卡组特召，或表侧表示的光·暗属性同调怪兽的特殊召唤
function s.counterfilter(c)
	return not c:IsSummonLocation(LOCATION_EXTRA)
		or (c:IsAttribute(ATTRIBUTE_LIGHT+ATTRIBUTE_DARK) and c:IsType(TYPE_SYNCHRO) and c:IsFaceup())
end
-- 特召限制过滤函数：禁止从额外卡组特殊召唤非光·暗属性同调怪兽
function s.splimit(e,c)
	return not (c:IsAttribute(ATTRIBUTE_LIGHT+ATTRIBUTE_DARK) and c:IsType(TYPE_SYNCHRO)) and c:IsLocation(LOCATION_EXTRA)
end
-- ①效果的誓约代价：检查本回合未违规特召并施加直到回合结束的额外卡组特召限制
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查本回合己方是否尚未进行过光·暗属性同调怪兽以外的额外卡组特殊召唤
	if chk==0 then return Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0 end
	-- 这张卡发动的回合，自己不是光·暗属性同调怪兽不能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	-- 将上述特召限制效果注册到己方玩家身上，持续至回合结束
	Duel.RegisterEffect(e1,tp)
end
-- 筛选可特殊召唤到对方主要怪兽区，且组内另存在可放置在己方魔陷区的卡片的组合
function s.spfilter(c,tp,e,g)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,1-tp,0x1f)
		and g:IsExists(s.setfilter,1,c,tp)
end
-- 筛选未被禁止且满足己方魔陷区场上唯一性检查的卡片
function s.setfilter(c,tp)
	return not c:IsForbidden()
		and c:CheckUniqueOnField(tp,LOCATION_SZONE)
end
-- 子组校验函数：判断选出的2张卡中是否至少有1张能作为特召对象且另1张能放置
function s.gcheck(g,e,tp)
	return g:IsExists(s.spfilter,1,nil,tp,e,g)
end
-- 筛选额外卡组中同名卡不存在于己方表侧魔陷区的「具象天使」怪兽
function s.effilter(c,tp)
	return c:IsSetCard(0x1e2)
		-- 检查己方魔陷区是否存在与该卡同名的表侧表示卡片
		and not Duel.IsExistingMatchingCard(aux.AND(Card.IsFaceup,Card.IsCode),tp,LOCATION_SZONE,0,1,nil,c:GetCode())
end
-- ①效果的发动检查：计算己方魔陷区所需空位、检查对方主要怪兽区空位以及额外卡组是否能组成合法的2张卡子组
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local ct=0
	if e:IsHasType(EFFECT_TYPE_ACTIVATE) and not e:GetHandler():IsLocation(LOCATION_SZONE) then
		ct=1
	end
	-- 获取额外卡组中所有同名卡不在己方魔陷区存在的「具象天使」卡
	local g=Duel.GetMatchingGroup(s.effilter,tp,LOCATION_EXTRA,0,nil,tp)
	-- 检查己方魔陷区空位是否足够（若卡片从手卡发动则需预留自身占用的1格）
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>ct
		-- 检查对方主要怪兽区是否存在可用空位
		and Duel.GetLocationCount(1-tp,LOCATION_MZONE,tp)>0
		and g:CheckSubGroup(s.gcheck,2,2,e,tp) end
	-- 声明将从额外卡组特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ①效果的处理：确认双方空位与合法组合后，选2张「具象天使」怪兽，1只特召至对方场、另1只当作永续魔法表侧放置己方魔陷区
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 确认己方魔陷区至少有1个空位
	if Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 确认对方主要怪兽区至少有1个空位
		and Duel.GetLocationCount(1-tp,LOCATION_MZONE,tp)>0 then
		-- 重新获取额外卡组中同名卡不在己方魔陷区存在的「具象天使」卡
		local g=Duel.GetMatchingGroup(s.effilter,tp,LOCATION_EXTRA,0,nil,tp)
		if g:CheckSubGroup(s.gcheck,2,2,e,tp) then
			-- 提示己方玩家选择卡片
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SELECT)  --"请选择"
			local tg=g:SelectSubGroup(tp,s.gcheck,false,2,2,e,tp)
			-- 【诊断说明/YGO308-低风险防御性提示】静态分析提示 tg 未判空；实际上第77行已先执行 g:CheckSubGroup(s.gcheck,2,2,e,tp) 且第79行 cancelable 传 false，正常执行时 SelectSubGroup 不会返回 nil，无实际崩溃风险。但为与作者自身的 GetCount 检查保持一致的防御性习惯，建议仍写为 if tg and tg:GetCount()>1 then
			if tg:GetCount()>1 then
				-- 提示己方玩家选择要特殊召唤到对方场上的怪兽
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
				local sg=tg:FilterSelect(tp,s.spfilter,1,1,nil,tp,e,tg)
				tg:Sub(sg)
				local sc=sg:GetFirst()
				local pc=tg:GetFirst()
				if pc:IsType(TYPE_MONSTER) then
					-- 将选中的1只「具象天使」怪兽表侧表示特殊召唤到对方的主要怪兽区域
					Duel.SpecialSummon(sc,0,tp,1-tp,false,false,POS_FACEUP,0x1f)
					-- 将另1只「具象天使」怪兽表侧表示移动到己方的魔法与陷阱区域
					Duel.MoveToField(pc,tp,tp,LOCATION_SZONE,POS_FACEUP,true)
					-- 当作永续魔法卡使用（给予不可无效的 EFFECT_CHANGE_TYPE 效果，将其卡片类型改为永续魔法，离场或覆盖时重置）
					local e1=Effect.CreateEffect(e:GetHandler())
					e1:SetCode(EFFECT_CHANGE_TYPE)
					e1:SetType(EFFECT_TYPE_SINGLE)
					e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
					e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
					e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
					pc:RegisterEffect(e1)
				end
			end
		end
	end
end
-- 筛选己方墓地或表侧除外状态的、「具象天使的对峙格位」以外且可回卡组的「具象天使」卡
function s.tdfilter(c)
	return c:IsFaceupEx() and not c:IsCode(id) and c:IsSetCard(0x1e2) and c:IsAbleToDeck()
end
-- ②效果的发动检查：确认存在至少1张可回收的卡片并声明操作信息
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查己方墓地·除外状态是否存在至少1张满足条件的「具象天使」卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.tdfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) end
	-- 声明将从己方墓地·除外状态把卡片返回卡组的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
end
-- ②效果的处理：选择最多5张满足条件的「具象天使」卡（受王家长眠之谷限制）返回卡组并洗切
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取己方墓地·除外状态中满足条件且不受王家长眠之谷限制的卡片组
	local sg=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.tdfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
	if sg:GetCount()<1 then return end
	-- 提示己方玩家选择要返回卡组的卡片
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	local g=sg:Select(tp,1,5,nil)
	if g:GetCount()>0 then
		-- 向双方高亮提示选中的要返回卡组的卡片
		Duel.HintSelection(g)
		-- 将选中的卡片返回持有者卡组并洗切
		Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
