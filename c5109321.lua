--R.B.ジャンプ・ナンバー
-- 效果：
-- 这张卡发动的回合，自己若非原本攻击力是1500以下的机械族怪兽则不能从额外卡组特殊召唤。
-- ①：同名卡不在自己场上存在的1只「反叛曲机器人」怪兽从卡组·额外卡组特殊召唤。
-- ②：自己场上的「反叛曲机器人」怪兽被战斗·效果破坏的场合，可以作为代替把墓地的这张卡除外。
local s,id,o=GetID()
-- 注册卡片效果：包括卡组·额外卡组特殊召唤「反叛曲机器人」怪兽的①效果、墓地除外代替破坏的②效果，以及用于誓约限制的额外卡组特召活动计数器。
function s.initial_effect(c)
	-- ①：同名卡不在自己场上存在的1只「反叛曲机器人」怪兽从卡组·额外卡组特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：自己场上的「反叛曲机器人」怪兽被战斗·效果破坏的场合，可以作为代替把墓地的这张卡除外。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EFFECT_DESTROY_REPLACE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetTarget(s.reptg)
	e2:SetValue(s.repval)
	e2:SetOperation(s.repop)
	c:RegisterEffect(e2)
	-- 注册自定义特殊召唤活动计数器，用于记录本回合是否从额外卡组特殊召唤过不符合条件的怪兽。注：静态分析提示(YGO346) s.counterfilter 未校验 c:IsFaceup()，因额外卡组几乎不存在里侧特召，实际对局基本无影响，属防御性建议，补充 IsFaceup() 可更严谨。
	Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,s.counterfilter)
end
-- 定义额外卡组特召计数器的过滤函数：非额外卡组特召，或为原本攻击力1500以下且非问号的机械族怪兽时视为合法。注：静态分析(YGO346)建议补充 c:IsFaceup() 以严谨排除里侧特召怪兽。
function s.counterfilter(c)
	return not c:IsSummonLocation(LOCATION_EXTRA) or c:IsRace(RACE_MACHINE) and c:GetTextAttack()>=0 and c:GetTextAttack()<=1500
end
-- 定义发动誓约代价：确认本回合未曾从额外卡组特召过不符合条件的怪兽，并在本回合剩余时间内施加只能从额外卡组特召原本攻击力1500以下机械族怪兽的限制。
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：确认本回合内自己未曾从额外卡组特殊召唤过不符合誓约条件的怪兽。
	if chk==0 then return Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0 end
	-- 这张卡发动的回合，自己若非原本攻击力是1500以下的机械族怪兽则不能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	-- 将本回合从额外卡组特殊召唤限制的誓约效果注册到己方玩家。
	Duel.RegisterEffect(e1,tp)
end
-- 定义额外卡组特召限制条件：拒绝原本攻击力大于1500（或问号）或非机械族的额外卡组怪兽。
function s.splimit(e,c)
	return c:IsLocation(LOCATION_EXTRA) and not (c:IsRace(RACE_MACHINE) and c:GetTextAttack()>=0 and c:GetTextAttack()<=1500)
end
-- 过滤可特殊召唤的「反叛曲机器人」怪兽：可被特召、不违反誓约限制（校验代价时）、自己场上无表侧同名卡，且对应卡组或额外卡组有可用的特殊召唤格子。
function s.spfilter(c,e,tp,cost)
	return c:IsSetCard(0x1cf) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		and (not cost or not s.splimit(e,c))
		-- 排除自己场上已经表侧表示存在同名卡的怪兽。
		and not Duel.IsExistingMatchingCard(aux.AND(Card.IsFaceup,Card.IsCode),tp,LOCATION_ONFIELD,0,1,nil,c:GetCode())
		-- 若怪兽位于卡组，则检查自己主要怪兽区是否有可用空位。
		and (c:IsLocation(LOCATION_DECK) and Duel.GetMZoneCount(tp)>0
			-- 若怪兽位于额外卡组，则检查自己场上是否有可用于从额外卡组特召该怪兽的空位。
			or c:IsLocation(LOCATION_EXTRA) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0)
end
-- ①效果的发动检查与信息设置：确认卡组或额外卡组中存在可特召的合法目标，并登记特殊召唤操作信息。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认卡组或额外卡组至少存在1只满足条件的「反叛曲机器人」怪兽（且在需校验代价时符合誓约限制）。
	if chk==0 then return Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK+LOCATION_EXTRA,0,1,nil,e,tp,e:IsCostChecked()) end
	-- 向引擎登记本效果包含从自己卡组或额外卡组特殊召唤1只怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_EXTRA)
end
-- 定义①效果的处理：提示己方从卡组或额外卡组选择1只符合条件的「反叛曲机器人」怪兽并表侧特殊召唤。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 向己方玩家发送选择要特殊召唤的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让己方玩家从卡组或额外卡组选择1只满足条件的「反叛曲机器人」怪兽。
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK+LOCATION_EXTRA,0,1,1,nil,e,tp,false)
	if g:GetCount()>0 then
		-- 将选中的怪兽表侧特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 过滤符合代替破坏条件的卡：自己场上表侧表示、因战斗或效果即将被破坏且尚未被其他代破效果保护的「反叛曲机器人」怪兽。
function s.repfilter(c,tp)
	return c:IsFaceup() and c:IsSetCard(0x1cf) and c:IsType(TYPE_MONSTER)
		and c:IsOnField() and c:IsControler(tp) and c:IsReason(REASON_EFFECT+REASON_BATTLE) and not c:IsReason(REASON_REPLACE)
end
-- ②效果的代替破坏目标检查：确认墓地的这张卡可被除外且事件中有符合条件的己方「反叛曲机器人」怪兽，然后询问玩家是否适用代替破坏。
function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToRemove() and eg:IsExists(s.repfilter,1,nil,tp) end
	-- 询问己方玩家是否适用墓地这张卡的代替破坏效果。
	return Duel.SelectEffectYesNo(tp,e:GetHandler(),96)
end
-- 判定给定的即将破坏的卡是否属于被本效果代替破坏的对象。
function s.repval(e,c)
	return s.repfilter(c,e:GetHandlerPlayer())
end
-- 定义代替破坏的实际操作：将墓地的这张卡表侧除外。
function s.repop(e,tp,eg,ep,ev,re,r,rp)
	-- 以效果原因将墓地的这张卡表侧表示除外。
	Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_EFFECT)
end
