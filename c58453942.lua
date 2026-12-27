--サイコ・ウォールド
-- 效果：
-- 支付800基本分发动。自己场上表侧表示存在的1只念动力族怪兽在同1次的战斗阶段中可以作2次攻击。这个效果发动的回合这张卡不能攻击。
function c58453942.initial_effect(c)
	-- 支付800基本分发动。自己场上表侧表示存在的1只念动力族怪兽在同1次的战斗阶段中可以作2次攻击。这个效果发动的回合这张卡不能攻击。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(58453942,0))  --"多次攻击"
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c58453942.condition)
	e1:SetCost(c58453942.cost)
	e1:SetTarget(c58453942.target)
	e1:SetOperation(c58453942.operation)
	c:RegisterEffect(e1)
end
-- 检查发动条件：回合玩家必须能够进入战斗阶段
function c58453942.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合是否可以进入战斗阶段
	return Duel.IsAbleToEnterBP()
end
-- 发动代价函数：检查并支付800基本分，同时给这张卡施加本回合不能攻击的誓约限制
function c58453942.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动玩家的基本分是否足够支付800
	if chk==0 then return Duel.CheckLPCost(tp,800) end
	-- 支付800基本分
	Duel.PayLPCost(tp,800)
	-- 这个效果发动的回合这张卡不能攻击。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_CANNOT_ATTACK)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_OATH)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	e:GetHandler():RegisterEffect(e1)
end
-- 筛选自己场上表侧表示、念动力族且尚未获得额外攻击次数效果的怪兽
function c58453942.filter(c)
	return c:IsFaceup() and c:IsRace(RACE_PSYCHO) and c:GetEffectCount(EFFECT_EXTRA_ATTACK)==0
end
-- 取对象检测与选择函数：chk==0时检查除自身外存在合法目标并选1只作为对象；chkc分支负责转移对象时的合法性校验
function c58453942.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 真实缺陷[YGO304]：对象转移校验chkc分支缺少自身排除（应补充 and chkc~=e:GetHandler()），与同函数Duel.IsExistingTarget/Duel.SelectTarget排除e:GetHandler()不一致；按官方裁定本卡效果不能以自身为对象，若被暗迁士等效果转移对象则可能非法将对象转移至「念力蜗牛」自身
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c58453942.filter(chkc) end
	-- 检查自己怪兽区是否存在除这张卡自身外至少1只满足filter条件的表侧表示念动力族怪兽
	if chk==0 then return Duel.IsExistingTarget(c58453942.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 提示发动玩家选择表侧表示的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 从自己怪兽区选择1只除这张卡自身外满足filter条件的念动力族怪兽作为对象
	Duel.SelectTarget(tp,c58453942.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
end
-- 效果处理函数：若对象仍在连锁且为念动力族，则赋予其本回合内额外1次攻击机会（总计可攻击2次）
function c58453942.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsRace(RACE_PSYCHO) then
		-- 自己场上表侧表示存在的1只念动力族怪兽在同1次的战斗阶段中可以作2次攻击。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_EXTRA_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetValue(1)
		tc:RegisterEffect(e1)
	end
end
