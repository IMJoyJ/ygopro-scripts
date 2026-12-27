--子狸ぽんぽこ
-- 效果：
-- 这张卡召唤成功时，可以从卡组把「子狸 嘭嘭」以外的1只兽族·2星怪兽里侧守备表示特殊召唤。这个效果发动的回合，自己不能把兽族以外的怪兽特殊召唤。
function c92729410.initial_effect(c)
	-- 这张卡召唤成功时，可以从卡组把「子狸 嘭嘭」以外的1只兽族·2星怪兽里侧守备表示特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(92729410,0))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_MSET)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetCost(c92729410.spcost)
	e2:SetTarget(c92729410.sptg)
	e2:SetOperation(c92729410.spop)
	c:RegisterEffect(e2)
	-- 注册自定义活动计数器（92729410）以追踪本回合玩家是否特殊召唤过兽族以外的怪兽【YGO346核实为误报/不适用：子狸嘭嘭自身效果即里侧守备表示特召兽族怪兽并向对方确认，OCG裁定下里侧特召的兽族怪兽不视作违背限制；若按诊断强加 c:IsFaceup() 反而会在本回合先里侧特召兽族怪兽时误阻本卡发动，且 ocgcore 中 card::get_race() 在里侧表示时仍会返回 data.race】
	Duel.AddCustomActivityCounter(92729410,ACTIVITY_SPSUMMON,c92729410.counterfilter)
end
-- 定义计数器过滤函数：判断特殊召唤的怪兽是否为兽族（返回 false 时计数器递增，阻止本效果发动）
function c92729410.counterfilter(c)
	return c:IsRace(RACE_BEAST)
end
-- 定义特殊召唤效果的代价：检查本回合未特殊召唤过非兽族怪兽，并施加本回合不能特殊召唤兽族以外怪兽的誓约限制
function c92729410.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查玩家本回合是否未进行过兽族以外怪兽的特殊召唤（自定义活动计数器值为 0）
	if chk==0 then return Duel.GetCustomActivityCount(92729410,tp,ACTIVITY_SPSUMMON)==0 end
	-- 这个效果发动的回合，自己不能把兽族以外的怪兽特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c92729410.splimit)
	-- 向玩家 tp 注册持续到回合结束时的特殊召唤限制誓约效果 e1
	Duel.RegisterEffect(e1,tp)
end
-- 定义限制目标函数：返回真表示禁止特殊召唤（种族不等于兽族的怪兽；注：此处用 GetRace()~=RACE_BEAST 对单种族怪兽等价于 not IsRace(RACE_BEAST)）
function c92729410.splimit(e,c)
	return c:GetRace()~=RACE_BEAST
end
-- 定义卡组特召目标过滤函数：不是「子狸 嘭嘭」、等级为2、兽族，且能以里侧守备表示被本效果特殊召唤
function c92729410.filter(c,e,tp)
	return not c:IsCode(92729410) and c:IsLevel(2) and c:IsRace(RACE_BEAST)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEDOWN_DEFENSE)
end
-- 定义效果的对象与操作信息：发动条件检查自己怪兽区有空位且卡组存在满足条件的怪兽，并登记从卡组特殊召唤的操作信息
function c92729410.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区域是否有至少1个空位可供特殊召唤
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己卡组中是否存在至少1只满足过滤条件的兽族·2星怪兽
		and Duel.IsExistingMatchingCard(c92729410.filter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 登记从自己卡组特殊召唤1只怪兽（CATEGORY_SPECIAL_SUMMON）的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- 定义效果的处理：确认仍有空位后从卡组选取1只符合条件的怪兽里侧守备表示特殊召唤，并给对方确认
function c92729410.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次检查自己怪兽区域是否有空位，若无则终止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向操作玩家 tp 发送选择要特殊召唤的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己卡组选择1只满足过滤条件的兽族·2星怪兽
	local g=Duel.SelectMatchingCard(tp,c92729410.filter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽以里侧守备表示特殊召唤到自己怪兽区域
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEDOWN_DEFENSE)
		-- 将里侧守备表示特殊召唤的卡向对方玩家确认以核验其符合条件
		Duel.ConfirmCards(1-tp,g)
	end
end
