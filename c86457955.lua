--Angelechy Opposition
local s,id,o=GetID()
-- 注册这张卡的效果：从额外卡组特召并放置「具象天使」怪兽的发动效果、墓地除外回收卡组卡片的起动效果，以及额外卡组特殊召唤限制的全局活动计数器
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：从自己的额外卡组选2只自己魔法与陷阱区域没有同名卡表侧表示存在的「具象天使」怪兽，那之内的1只在对方场上特殊召唤，另1只当作永续魔法卡在自己的魔法与陷阱区域表侧表示放置。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外才能发动。从自己的墓地·除外状态的这个卡名以外的「具象天使」卡之中选1～5张回到卡组。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_GRAVE_ACTION)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	-- 设置效果②的代价为把墓地的这张卡除外
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.tdtg)
	e2:SetOperation(s.tdop)
	c:RegisterEffect(e2)
	-- 注册自定义特殊召唤活动计数器，用于判定本回合是否已违反额外卡组特殊召唤限制
	Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,s.counterfilter)
end
-- 计数器过滤函数：若非从额外卡组特殊召唤，或特殊召唤的是表侧表示的光·暗属性同调怪兽则返回真
function s.counterfilter(c)
	return not c:IsSummonLocation(LOCATION_EXTRA)
		or (c:IsAttribute(ATTRIBUTE_LIGHT+ATTRIBUTE_DARK) and c:IsType(TYPE_SYNCHRO) and c:IsFaceup())
end
-- 特殊召唤限制条件：禁止从额外卡组特殊召唤光·暗属性同调怪兽以外的怪兽
function s.splimit(e,c)
	return not (c:IsAttribute(ATTRIBUTE_LIGHT+ATTRIBUTE_DARK) and c:IsType(TYPE_SYNCHRO)) and c:IsLocation(LOCATION_EXTRA)
end
-- 效果①的发动代价：确认本回合未从额外卡组特召限制以外的怪兽，并施加持续到回合结束的额外卡组特召限制誓约
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动玩家本回合的违规特殊召唤次数是否为0
	if chk==0 then return Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0 end
	-- 这张卡发动的回合，自己不是光·暗属性同调怪兽不能从额外卡组特殊召唤。①：从自己的额外卡组选2只自己魔法与陷阱区域没有同名卡表侧表示存在的「具象天使」怪兽，那之内的1只在对方场上特殊召唤，另1只当作永续魔法卡在自己的魔法与陷阱区域表侧表示放置。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	-- 为发动玩家注册持续到回合结束阶段的额外卡组特殊召唤限制效果
	Duel.RegisterEffect(e1,tp)
end
-- 过滤函数：判断该卡能否在对方场上表侧表示特殊召唤，且剩余卡组中存在可放置到自己魔陷区的卡
function s.spfilter(c,tp,e,g)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,1-tp,0x1f)
		and g:IsExists(s.setfilter,1,c,tp)
end
-- 过滤函数：判断该卡未被禁止且满足在自己魔法与陷阱区域表侧表示放置的场上唯一性限制
function s.setfilter(c,tp)
	return not c:IsForbidden()
		and c:CheckUniqueOnField(tp,LOCATION_SZONE)
end
-- 子卡组校验函数：判断选出的2张卡中是否至少有1张能特召到对方场上且另1张能放置到自己魔陷区
function s.gcheck(g,e,tp)
	return g:IsExists(s.spfilter,1,nil,tp,e,g)
end
-- 过滤函数：筛选自己魔法与陷阱区域不存在同名卡表侧表示的「具象天使」卡
function s.effilter(c,tp)
	return c:IsSetCard(0x1e2)
		-- 检查自己魔法与陷阱区域是否不存在与该卡同名的表侧表示卡
		and not Duel.IsExistingMatchingCard(aux.AND(Card.IsFaceup,Card.IsCode),tp,LOCATION_SZONE,0,1,nil,c:GetCode())
end
-- 效果①的目标检查（部分）：计算魔陷区所需空位，检查双方区域空位及额外卡组是否存在合法的2张「具象天使」怪兽组合
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local ct=0
	if e:IsHasType(EFFECT_TYPE_ACTIVATE) and not e:GetHandler():IsLocation(LOCATION_SZONE) then
		ct=1
	end
	-- 获取自己额外卡组中满足条件的「具象天使」卡片组
	local g=Duel.GetMatchingGroup(s.effilter,tp,LOCATION_EXTRA,0,nil,tp)
	-- 检查自己魔法与陷阱区域的可用空位是否大于所需空位数ct
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>ct
		-- 检查对方主要怪兽区是否至少有1个可供自己特殊召唤怪兽的空位
		and Duel.GetLocationCount(1-tp,LOCATION_MZONE,tp)>0
		and g:CheckSubGroup(s.gcheck,2,2,e,tp) end
	-- 声明将从自己额外卡组特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 效果①的处理：从额外卡组选2只「具象天使」怪兽，将其中1只在对方场上特殊召唤，另1只作为永续魔法在自己魔陷区表侧表示放置
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 效果处理时再次检查自己魔法与陷阱区域是否有可用空位
	if Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 效果处理时再次检查对方主要怪兽区是否有可用空位
		and Duel.GetLocationCount(1-tp,LOCATION_MZONE,tp)>0 then
		-- 重新获取自己额外卡组中符合条件的「具象天使」卡片组
		local g=Duel.GetMatchingGroup(s.effilter,tp,LOCATION_EXTRA,0,nil,tp)
		if g:CheckSubGroup(s.gcheck,2,2,e,tp) then
			-- 发送提示，让玩家从额外卡组选择2张「具象天使」卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SELECT)  --"请选择"
			local tg=g:SelectSubGroup(tp,s.gcheck,false,2,2,e,tp)
			if tg:GetCount()>1 then
				-- 发送提示，让玩家从所选2张卡中挑选1张要特殊召唤的卡
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
				local sg=tg:FilterSelect(tp,s.spfilter,1,1,nil,tp,e,tg)
				tg:Sub(sg)
				local sc=sg:GetFirst()
				local pc=tg:GetFirst()
				if pc:IsType(TYPE_MONSTER) then
					-- 将选出的怪兽以表侧表示特殊召唤到对方主要怪兽区
					Duel.SpecialSummon(sc,0,tp,1-tp,false,false,POS_FACEUP,0x1f)
					-- 将另一张怪兽以表侧表示移动到自己的魔法与陷阱区域
					Duel.MoveToField(pc,tp,tp,LOCATION_SZONE,POS_FACEUP,true)
					-- （另1只）当作永续魔法卡在自己的魔法与陷阱区域表侧表示放置。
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
-- 过滤函数：筛选表侧存在、非此卡名、属于「具象天使」且能返回卡组的卡
function s.tdfilter(c)
	return c:IsFaceupEx() and not c:IsCode(id) and c:IsSetCard(0x1e2) and c:IsAbleToDeck()
end
-- 效果②的目标检查：确认自己墓地或除外状态存在可回收的「具象天使」卡并声明回卡组操作信息
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己墓地或除外状态是否存在至少1张满足条件的「具象天使」卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.tdfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) end
	-- 声明将从自己墓地·除外状态把卡返回卡组的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
end
-- 效果②的处理：从自己墓地·除外状态选择1～5张符合条件的「具象天使」卡返回卡组洗切
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己墓地·除外状态中经过王家长眠之谷保护过滤的可回收卡片组
	local sg=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.tdfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
	if sg:GetCount()<1 then return end
	-- 发送提示，让玩家选择要返回卡组的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	local g=sg:Select(tp,1,5,nil)
	if g:GetCount()>0 then
		-- 向双方展示选中的要返回卡组的卡
		Duel.HintSelection(g)
		-- 将选中的卡以效果洗回原持有者卡组
		Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
