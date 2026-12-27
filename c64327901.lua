--百鬼羅刹大集会
-- 效果：
-- 这个卡名的③的效果1回合只能使用1次。
-- ①：自己场上的「哥布林」怪兽的攻击力上升自己场上的「哥布林」怪兽数量×300。
-- ②：自己在通常召唤外加上只有1次，自己主要阶段可以把1只「哥布林」怪兽召唤。
-- ③：可以以自己场上2只「哥布林」怪兽为对象，从以下效果选择1个发动。
-- ●那之内1只的等级变成和另1只的等级相同。
-- ●那2只的等级变成各自的原本等级合计的等级。
local s,id,o=GetID()
-- 初始化卡片效果：注册永续魔法发动许可效果 e0，以及①攻击力上升、②追加通常召唤次数、③变更 2 只「哥布林」怪兽等级的三个效果。
function s.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)
	-- ①：自己场上的「哥布林」怪兽的攻击力上升自己场上的「哥布林」怪兽数量×300。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetRange(LOCATION_SZONE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	-- 设置效果 e1 的适用对象为卡名包含「哥布林」(0xac) 的怪兽。
	e1:SetTarget(aux.TargetBoolFunction(Card.IsSetCard,0xac))
	e1:SetValue(s.atkval)
	c:RegisterEffect(e1)
	-- ②：自己在通常召唤外加上只有1次，自己主要阶段可以把1只「哥布林」怪兽召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"使用「百鬼罗刹大集会」的效果召唤"
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_EXTRA_SUMMON_COUNT)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(LOCATION_HAND+LOCATION_MZONE,0)
	-- 设置效果 e2 可追加通常召唤的对象为卡名包含「哥布林」(0xac) 的怪兽。
	e2:SetTarget(aux.TargetBoolFunction(Card.IsSetCard,0xac))
	c:RegisterEffect(e2)
	-- ③：可以以自己场上2只「哥布林」怪兽为对象，从以下效果选择1个发动。●那之内1只的等级变成和另1只的等级相同。●那2只的等级变成各自的原本等级合计的等级。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"等级变化"
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_SZONE)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCountLimit(1,id)
	e3:SetTarget(s.target)
	e3:SetOperation(s.operation)
	c:RegisterEffect(e3)
end
-- 计数过滤函数：判断卡片是否为表侧表示且属于「哥布林」(0xac) 字段的卡。
function s.filter(c)
	return c:IsFaceup() and c:IsSetCard(0xac)
end
-- 计算效果 e1 的攻击力上升值：按受影响怪兽控制者场上表侧表示的「哥布林」怪兽数量×300 计算。
function s.atkval(e,c)
	-- 获取控制者怪兽区中满足 filter 条件的卡片数量并乘以 300 作为攻击力加成数值。
	return Duel.GetMatchingGroupCount(s.filter,c:GetControler(),LOCATION_MZONE,0,nil)*300
end
-- 等级变更目标过滤函数：检查卡片是否为表侧表示、属于「哥布林」(0xac) 字段、属于怪兽、等级 1 以上，且可成为效果 e 的对象。
function s.lvfilter(c,e)
	return c:IsFaceup() and c:IsSetCard(0xac) and c:IsType(TYPE_MONSTER) and c:IsLevelAbove(1) and c:IsCanBeEffectTarget(e)
end
-- 效果 e3 的目标（Target）函数：校验转对象合法性（此处存在 YGO304 缺陷），确认己方场上有至少 2 只符合条件的「哥布林」怪兽后取对象，并让玩家选择两个分支效果之一记录到 label。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- [Warning / YGO304] 真实脚本缺陷：if chkc 分支既缺少位置限定 chkc:IsLocation(LOCATION_MZONE)，又误用了仅检查 IsFaceup() 与 IsSetCard(0xac) 的 s.filter(chkc) 而非 s.lvfilter(chkc,e)（漏检怪兽类型、等级 1 以上及 IsCanBeEffectTarget），当暗迁士等转移对象效果发动时，可能非法将对象转移至魔陷区/除外区等非怪兽区或无等级的「哥布林」怪兽/魔陷卡上。应改为 chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.lvfilter(chkc,e)。
	if chkc then return s.filter(chkc) and chkc:IsControler(tp) end
	-- 发动前检测：确认己方怪兽区存在至少 2 只满足 lvfilter 条件且可作为对象的「哥布林」怪兽。
	if chk==0 then return Duel.IsExistingTarget(s.lvfilter,tp,LOCATION_MZONE,0,2,nil,e) end
	-- 让玩家 tp 从己方怪兽区选择 2 只满足 lvfilter 条件的怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,s.lvfilter,tp,LOCATION_MZONE,0,2,2,nil,e)
	local tc1=g:GetFirst()
	local tc2=g:GetNext()
	local lv1=tc1:GetLevel()
	local lv2=tc2:GetLevel()
	local op=aux.SelectFromOptions(tp,{lv1~=lv2,aux.Stringid(id,2)},{true,aux.Stringid(id,3)})  --"那之内1只的等级变成和另1只的等级相同/那2只的等级变成各自的原本等级合计的等级"
	e:SetLabel(op)
end
-- 效果处理时的对象校验函数：检查对象怪兽是否仍保持表侧表示且与效果 e 维持联系。
function s.tgfilter(c,e)
	return c:IsFaceup() and c:IsRelateToEffect(e)
end
-- 效果 e3 的处理（Operation）函数：筛出仍为表侧且有联系的对象怪兽（不足 2 只则不处理），按发动时所选分支将其中 1 只等级变为与另 1 只相同，或将 2 只等级变为两者当前等级之和（注：脚本按 GetLevel() 取当前等级，与卡文「原本等级合计」在等级被改过时存在偏差）。
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁的全部对象卡片组，并过滤保留仍表侧表示且与效果 e 有联系的卡。
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(s.tgfilter,nil,e)
	if g:GetCount()<2 then return end
	local tc1=g:GetFirst()
	local tc2=g:GetNext()
	local lv1=tc1:GetLevel()
	local lv2=tc2:GetLevel()
	if e:GetLabel()==1 then
		-- 向玩家 tp 发送选择提示：请选择另1只怪兽（等级不变）。
		Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id,4))  --"请选择另1只怪兽（等级不变）"
		local g1=g:Select(tp,1,1,nil)
		local lv=g1:GetFirst():GetLevel()
		local sc=(g-g1):GetFirst()
		-- ●那之内1只的等级变成和另1只的等级相同。（将另一只怪兽的等级设定为被选中怪兽的等级 lv，直到离场或变里侧）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_LEVEL)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetValue(lv)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		sc:RegisterEffect(e1)
	else
		local tc=g:GetFirst()
		while tc do
		-- ●那2只的等级变成各自的原本等级合计的等级。（注：脚本实际使用 lv1+lv2 即当前等级之和而非 GetOriginalLevel() 原本等级之和，若对象等级已被其他效果改动则与卡文不符）
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_CHANGE_LEVEL)
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e2:SetValue(lv1+lv2)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
		tc=g:GetNext()
		end
	end
end
