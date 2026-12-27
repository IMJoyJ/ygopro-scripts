--ヴァンパイア・シフト
-- 效果：
-- 自己的场地卡区域没有卡存在，自己场上表侧表示存在的怪兽只有不死族怪兽的场合才能发动。从卡组选1张「吸血鬼帝国」发动。那之后，可以从自己墓地选1只名字带有「吸血鬼」的暗属性怪兽表侧守备表示特殊召唤。「吸血鬼移地」在1回合只能发动1张。
function c22900598.initial_effect(c)
	-- 记录卡名记述列表：注明本卡文本中记载了「吸血鬼帝国」(62188962)
	aux.AddCodeList(c,62188962)
	-- 自己的场地卡区域没有卡存在，自己场上表侧表示存在的怪兽只有不死族怪兽的场合才能发动。从卡组选1张「吸血鬼帝国」发动。那之后，可以从自己墓地选1只名字带有「吸血鬼」的暗属性怪兽表侧守备表示特殊召唤。「吸血鬼移地」在1回合只能发动1张。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,22900598+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(c22900598.condition)
	e1:SetTarget(c22900598.target)
	e1:SetOperation(c22900598.activate)
	c:RegisterEffect(e1)
end
-- 定义发动条件函数：要求自己场地区域无卡，且自己场上存在表侧表示怪兽并全部为不死族
function c22900598.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己场地区域是否没有卡存在，若有卡则不能发动
	if Duel.GetFieldCard(tp,LOCATION_FZONE,0)~=nil then return false end
	-- 获取自己场上所有表侧表示怪兽构成卡片组 g
	local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)
	return g:GetCount()>0 and g:FilterCount(Card.IsRace,nil,RACE_ZOMBIE)==g:GetCount()
end
-- 定义卡组过滤函数：筛出卡号为「吸血鬼帝国」(62188962)且其发动效果可由玩家 tp 在忽略位置与对象限制下发动的卡
function c22900598.filter(c,tp)
	return c:IsCode(62188962) and c:GetActivateEffect():IsActivatable(tp,true,true)
end
-- 定义发动目标检测函数：检查卡组是否存在可发动的「吸血鬼帝国」；【脚本缺陷 YGO265】未调用 SetOperationInfo 声明 LOCATION_GRAVE（且 e1:SetCategory 缺少 CATEGORY_GRAVE_SPSUMMON），会导致《屋敷童》《闭锁世界的冥神》等无法连锁（参见官方 FAQ fid=23215）
function c22900598.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动时点检查：确认自己卡组中至少有1张满足条件且可发动的「吸血鬼帝国」
	if chk==0 then return Duel.IsExistingMatchingCard(c22900598.filter,tp,LOCATION_DECK,0,1,nil,tp) end
end
-- 定义墓地特召过滤函数：筛出卡名含「吸血鬼」(0x8e)、暗属性且可被此效果表侧守备表示特殊召唤的怪兽
function c22900598.spfilter(c,e,tp)
	return c:IsSetCard(0x8e) and c:IsAttribute(ATTRIBUTE_DARK) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- 定义效果处理函数：从卡组将1张「吸血鬼帝国」表侧放到场地区域并执行其发动流程，随后可中断效果并从自己墓地选1只暗属性「吸血鬼」怪兽表侧守备表示特殊召唤
function c22900598.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 从自己卡组取得第1张满足过滤条件的「吸血鬼帝国」
	local tc=Duel.GetFirstMatchingCard(c22900598.filter,tp,LOCATION_DECK,0,nil,tp)
	if tc then
		-- 将选出的「吸血鬼帝国」以表侧表示移动到自己场地区域并立即适用其效果
		Duel.MoveToField(tc,tp,tp,LOCATION_FZONE,POS_FACEUP,true)
		local te=tc:GetActivateEffect()
		te:UseCountLimit(tp,1,true)
		local tep=tc:GetControler()
		local cost=te:GetCost()
		if cost then cost(te,tep,eg,ep,ev,re,r,rp,1) end
		-- 手动触发场地魔法发动相关事件(4179255)，通知依赖场地发动时点的效果
		Duel.RaiseEvent(tc,4179255,te,0,tp,tp,Duel.GetCurrentChain())
		-- 检查自己主要怪兽区域是否还有空位，若无空位则提前结束后续墓地特殊召唤处理
		if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
		-- 从自己墓地获取所有满足暗属性「吸血鬼」特召条件且不受王家长眠之谷限制的怪兽
		local sg=Duel.GetMatchingGroup(aux.NecroValleyFilter(c22900598.spfilter),tp,LOCATION_GRAVE,0,nil,e,tp)
		-- 若墓地有符合条件的怪兽，则询问玩家是否执行墓地特殊召唤
		if sg:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(22900598,0)) then  --"是否要从墓地选1只名字带有「吸血鬼」的暗属性怪兽表侧守备表示特殊召唤？"
			-- 中断效果处理，使之后的特殊召唤视为与前面的场地发动不同时处理
			Duel.BreakEffect()
			-- 设置玩家选择卡片时的提示信息为“请选择要特殊召唤的卡”
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			local g=sg:Select(tp,1,1,nil)
			-- 将所选的1只暗属性「吸血鬼」怪兽以表侧守备表示特殊召唤到自己场上；【真实脚本缺陷 YGO265】此处属于非取对象从墓地特殊召唤怪兽，但第7行 e1:SetCategory 未声明 CATEGORY_GRAVE_SPSUMMON 且 target 函数未调用 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)。经核查《屋敷童》(c73642296)及官方 FAQ fid=23215，无论发动时墓地是否存在对应怪兽都应能连锁《屋敷童》《闭锁世界的冥神》，当前写法会导致这些卡无法连锁
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
		end
	end
end
