--E-HERO ヘル・ゲイナー
-- 效果：
-- ①：自己主要阶段1把场上的这张卡除外，以自己场上1只恶魔族怪兽为对象才能发动。那只自己的恶魔族怪兽只要在场上表侧表示存在，同1次的战斗阶段中可以作2次攻击。
-- ②：这张卡为①的效果发动而被除外的场合，第2次的自己准备阶段发动。这张卡攻击表示特殊召唤。
function c95943058.initial_effect(c)
	-- ①：自己主要阶段1把场上的这张卡除外，以自己场上1只恶魔族怪兽为对象才能发动。那只自己的恶魔族怪兽只要在场上表侧表示存在，同1次的战斗阶段中可以作2次攻击。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(95943058,0))  --"两次攻击"
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c95943058.condition)
	e1:SetCost(c95943058.cost)
	e1:SetTarget(c95943058.target)
	e1:SetOperation(c95943058.operation)
	c:RegisterEffect(e1)
end
-- 效果①的发动条件：检查回合玩家当前是否能够进入战斗阶段（间接限制于主要阶段1且未受无法进入战阶等影响）
function c95943058.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 调用Duel.IsAbleToEnterBP判断当前是否允许进入战斗阶段
	return Duel.IsAbleToEnterBP()
end
-- 效果①的cost函数：检查并将这张卡作为cost从场上表侧除外
function c95943058.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToRemoveAsCost() end
	-- 将这张卡以表侧表示、REASON_COST为原因除外
	Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_COST)
end
-- 效果①的对象过滤条件：表侧表示、恶魔族且尚未获得EFFECT_EXTRA_ATTACK效果的怪兽
function c95943058.filter(c)
	return c:IsFaceup() and c:IsRace(RACE_FIEND) and not c:IsHasEffect(EFFECT_EXTRA_ATTACK)
end
-- 效果①的对象检查与选择：验证转对象chkc或确认自己场上除自身外有符合条件的恶魔族怪兽，并取其中1只作为对象
function c95943058.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【防御性提示/非实战缺陷（YGO304）】对象转移校验if chkc then缺少chkc~=e:GetHandler()，形式上与下方Duel.IsExistingTarget/SelectTarget排除自身的参数不一致。但因本效果cost已在发动时将自身从场上除外，转移对象时本卡已不在LOCATION_MZONE，chkc:IsLocation(LOCATION_MZONE)天然不会选中本卡；可按规范补上chkc~=e:GetHandler()以保持代码一致
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c95943058.filter(chkc) end
	-- 发动检查（chk==0）：确认自己场上除这张卡以外存在至少1只满足filter的可取对象怪兽
	if chk==0 then return Duel.IsExistingTarget(c95943058.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向操作玩家发送选择提示信息：请选择表侧表示的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让操作玩家从自己场上除这张卡以外的怪兽中选择1只满足filter的怪兽作为对象
	Duel.SelectTarget(tp,c95943058.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
end
-- 效果①的处理函数：若对象怪兽仍有效则赋予其永续存在期间同1次战斗阶段可作2次攻击的效果e1；同时在自身上注册第2次自己准备阶段强制从除外区攻击表示特殊召唤的诱发效果e2
function c95943058.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取效果①发动时指定的对象恶魔族怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 那只自己的恶魔族怪兽只要在场上表侧表示存在，同1次的战斗阶段中可以作2次攻击。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_EXTRA_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(1)
		tc:RegisterEffect(e1)
	end
	-- ②：这张卡为①的效果发动而被除外的场合，第2次的自己准备阶段发动。这张卡攻击表示特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(95943058,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetRange(LOCATION_REMOVED)
	e2:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e2:SetCountLimit(1)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_STANDBY+RESET_SELF_TURN,2)
	e2:SetCondition(c95943058.spcon)
	e2:SetTarget(c95943058.sptg)
	e2:SetOperation(c95943058.spop)
	-- 为效果e2设置Label为当前自己的回合计数+2，用于标记第2次的自己准备阶段
	e2:SetLabel(Duel.GetTurnCount(tp)+2)
	c:RegisterEffect(e2)
end
-- 效果e2的发动条件：检查当前为自己回合且自己的回合计数等于Label记录的目标回合数
function c95943058.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否为tp，且tp经过的回合数是否恰好达到发动时记录的回合数+2
	return Duel.GetTurnPlayer()==tp and e:GetLabel()==Duel.GetTurnCount(tp)
end
-- 效果e2的对象与操作信息函数：必发效果，声明将这张卡自身特殊召唤
function c95943058.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置操作信息：预计对这张卡自身执行特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 效果e2的处理函数：确认本卡仍与效果e2关联后，将其以表侧攻击表示特殊召唤到自己场上
function c95943058.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将这张卡自身以表侧攻击表示特殊召唤到自己场上
	Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP_ATTACK)
end
