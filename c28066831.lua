--ガスタ・サンボルト
-- 效果：
-- 这张卡被战斗破坏送去墓地的场合，那次战斗阶段结束时可以把自己墓地存在的1只名字带有「薰风」的怪兽从游戏中除外，从自己卡组把1只守备力1500以下的念动力族·风属性怪兽特殊召唤。
function c28066831.initial_effect(c)
	-- 这张卡被战斗破坏送去墓地的场合，那次战斗阶段结束时可以把自己墓地存在的1只名字带有「薰风」的怪兽从游戏中除外，从自己卡组把1只守备力1500以下的念动力族·风属性怪兽特殊召唤。（此e1作为战破送墓时的延迟效果登记器）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	-- 【真实脚本缺陷/YGO344】initial_effect中的战破延迟触发登记器 `e1`（EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS，EVENT_BATTLE_DESTROYED）缺少 `EFFECT_FLAG_CANNOT_DISABLE`。据 `ocgcore/effect.cpp:353`，若无此标记，当本卡在场上处于效果无效状态（如技能抽取、效果遮蒙者等）被战斗破坏送去墓地时，`flagop` 不会执行。实战影响：本应在墓地于战斗阶段结束时发动的延迟特召效果漏注册，违反OCG规则。正确写法：补充 `e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)`。
	e1:SetCode(EVENT_BATTLE_DESTROYED)
	e1:SetOperation(c28066831.flagop)
	c:RegisterEffect(e1)
end
-- 延迟登记回调函数：确认本卡因战斗破坏送去墓地后，动态在本卡上注册战斗阶段结束时在墓地发动的诱发选发效果
function c28066831.flagop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsLocation(LOCATION_GRAVE) or bit.band(c:GetReason(),REASON_BATTLE)==0 then return end
	-- 那次战斗阶段结束时可以把自己墓地存在的1只名字带有「薰风」的怪兽从游戏中除外，从自己卡组把1只守备力1500以下的念动力族·风属性怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(28066831,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_PHASE+PHASE_BATTLE)
	e1:SetRange(LOCATION_GRAVE)
	e1:SetCountLimit(1)
	e1:SetCost(c28066831.cost)
	e1:SetTarget(c28066831.target)
	e1:SetOperation(c28066831.operation)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	c:RegisterEffect(e1)
end
-- 代价过滤函数：筛选卡名含有「薰风」(0x10)、属于怪兽且可以作为代价除外的卡
function c28066831.costfilter(c)
	return c:IsSetCard(0x10) and c:IsType(TYPE_MONSTER) and c:IsAbleToRemoveAsCost()
end
-- 效果代价函数：从自己墓地选择1只「薰风」怪兽表侧除外
function c28066831.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己墓地是否存在至少1只满足costfilter条件的卡
	if chk==0 then return Duel.IsExistingMatchingCard(c28066831.costfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向己方玩家发送选择提示：“请选择要除外的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让己方从自己墓地选择1只满足costfilter条件的「薰风」怪兽
	local g=Duel.SelectMatchingCard(tp,c28066831.costfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 将选中的怪兽以表侧表示除外以支付发动代价(REASON_COST)
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- 特召过滤函数：筛选守备力1500以下、念动力族、风属性且可被特殊召唤的怪兽
function c28066831.filter(c,e,tp)
	return c:IsDefenseBelow(1500) and c:IsRace(RACE_PSYCHO) and c:IsAttribute(ATTRIBUTE_WIND)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果目标函数：检查己方怪兽区空位及卡组中是否存在满足特召条件的怪兽
function c28066831.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己主要怪兽区至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 且检查自己卡组是否存在至少1只满足filter条件的怪兽
		and Duel.IsExistingMatchingCard(c28066831.filter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 设置操作信息：预计从卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- 效果处理函数：再次检查空位后从自己卡组选择1只满足条件的怪兽并表侧特殊召唤
function c28066831.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 若己方怪兽区已无空位则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向己方玩家发送选择提示：“请选择要特殊召唤的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让己方从自己卡组选择1只满足filter条件的怪兽
	local g=Duel.SelectMatchingCard(tp,c28066831.filter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
