--ヘクサ・トルーデ
-- 效果：
-- ①：场地区域有「急流山的金宫」存在的场合，这张卡可以不用解放作召唤。
-- ②：1回合1次，场地区域有「急流山的金宫」存在的场合，以场上1张卡为对象才能发动。那张卡破坏，这个回合，这张卡在同1次的战斗阶段中最多2次可以向怪兽攻击。
-- ③：这张卡战斗破坏对方怪兽时，以自己场上1只表侧表示怪兽为对象才能发动。那只怪兽的攻击力上升400。
function c46294982.initial_effect(c)
	-- 记录这张卡的文本中记述了「急流山的金宫」（72283691）的卡名。
	aux.AddCodeList(c,72283691)
	-- ①：场地区域有「急流山的金宫」存在的场合，这张卡可以不用解放作召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(46294982,0))  --"不用解放作召唤"
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SUMMON_PROC)
	e1:SetCondition(c46294982.ntcon)
	c:RegisterEffect(e1)
	-- ②：1回合1次，场地区域有「急流山的金宫」存在的场合，以场上1张卡为对象才能发动。那张卡破坏，这个回合，这张卡在同1次的战斗阶段中最多2次可以向怪兽攻击。（注：官方日文FAQ明示对象为“这张卡以外的场上1张卡”，脚本IsExistingTarget/SelectTarget排除自身c符合官方裁定，但destg第46行的if chkc转移对象校验漏排除了自身，属YGO304真实缺陷。）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(46294982,1))
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1)
	e2:SetCondition(c46294982.descon)
	e2:SetTarget(c46294982.destg)
	e2:SetOperation(c46294982.desop)
	c:RegisterEffect(e2)
	-- ③：这张卡战斗破坏对方怪兽时，以自己场上1只表侧表示怪兽为对象才能发动。那只怪兽的攻击力上升400。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(46294982,2))
	e3:SetCategory(CATEGORY_ATKCHANGE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_BATTLE_DESTROYING)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	-- 设置触发条件为aux.bdocon，检查本卡是否与本次战斗相关且战斗破坏的是对方怪兽。
	e3:SetCondition(aux.bdocon)
	e3:SetTarget(c46294982.atktg)
	e3:SetOperation(c46294982.atkop)
	c:RegisterEffect(e3)
end
-- 定义无需解放作召唤的判断函数ntcon。
function c46294982.ntcon(e,c,minc)
	if c==nil then return true end
	-- 检查是否为通常召唤（minc==0）、本卡等级在5星以上，且任意一方场地区域存在「急流山的金宫」。
	return minc==0 and c:IsLevelAbove(5) and Duel.IsEnvironment(72283691,PLAYER_ALL,LOCATION_FZONE)
		-- 且检查本卡控制者的怪兽区域是否有可用空格。
		and Duel.GetLocationCount(c:GetControler(),LOCATION_MZONE)>0
end
-- 定义②效果的发动条件函数descon，检查场地区域是否存在「急流山的金宫」。
function c46294982.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查双方任一场地区域是否有「急流山的金宫」表侧表示存在。
	return Duel.IsEnvironment(72283691,PLAYER_ALL,LOCATION_FZONE)
end
-- 定义②效果的对象选择与合法性检查函数destg（注意if chkc分支漏写排除自身，详见第46行诊断）。
function c46294982.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实缺陷/YGO304】转移对象校验仅检查chkc:IsOnField()，缺少and chkc~=e:GetHandler()。官方FAQ确认②效果只能以“这张卡以外的场上1张卡”为对象，且同函数IsExistingTarget/SelectTarget也排除了自身c；若连锁中遭遇暗迁士等转移对象效果，可能将对象非法转移至本卡自身。应改为if chkc then return chkc:IsOnField() and chkc~=e:GetHandler() end。
	if chkc then return chkc:IsOnField() end
	local c=e:GetHandler()
	-- 检查双方场上是否存在至少1张除本卡自身外的可成为对象的卡。
	if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,c) end
	-- 向发动玩家发送提示信息，提示选择要破坏的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让发动玩家从双方场上选择1张除本卡自身外的卡作为对象。
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,c)
	-- 登记破坏该对象卡的OperationInfo。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- 定义②效果的处理函数desop：破坏对象卡，若成功破坏且本卡仍在场上与效果相关，则赋予本卡本回合最多2次向怪兽攻击的效果。
function c46294982.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本效果的对象卡tc。
	local tc=Duel.GetFirstTarget()
	-- 若对象卡与效果仍有联系且被成功以效果破坏，同时本卡也仍与效果有联系（未离场），则继续执行后续处理。
	if tc:IsRelateToEffect(e) and Duel.Destroy(tc,REASON_EFFECT)~=0 and c:IsRelateToEffect(e) then
		-- 这个回合，这张卡在同1次的战斗阶段中最多2次可以向怪兽攻击。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_EXTRA_ATTACK_MONSTER)
		e1:SetValue(1)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end
end
-- 定义③效果的对象选择函数atktg，筛选己方怪兽区域的表侧表示怪兽。
function c46294982.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsFaceup() and chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) end
	-- 检查己方怪兽区域是否存在至少1只可成为对象的表侧表示怪兽。
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,0,1,nil) end
	-- 向发动玩家发送提示信息，提示选择表侧表示的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让发动玩家选择己方怪兽区域1只表侧表示怪兽作为对象。
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,0,1,1,nil)
end
-- 定义③效果的处理函数atkop：若对象怪兽仍为表侧表示且与效果有联系，则使其攻击力上升400。
function c46294982.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本效果的对象怪兽tc。
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 那只怪兽的攻击力上升400。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(400)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
	end
end
