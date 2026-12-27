--ムカデの進軍
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：自己主要阶段才能发动。这张卡变成里侧守备表示（1回合只有1次）。
-- ②：这张卡反转的场合，以场上1只其他怪兽为对象才能发动。那只怪兽变成表侧攻击表示或里侧守备表示。
local s,id,o=GetID()
-- 初始化卡片效果：注册②反转诱发选发效果e1（同名卡1回合1次）与①主要阶段起动效果e2（1回合1次）
function s.initial_effect(c)
	-- 这个卡名的②的效果1回合只能使用1次。②：这张卡反转的场合，以场上1只其他怪兽为对象才能发动。那只怪兽变成表侧攻击表示或里侧守备表示。（注：target的chkc分支漏排除自身，详见第30行）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"改变其他怪兽的表现形式"
	e1:SetCategory(CATEGORY_POSITION+CATEGORY_MSET)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_FLIP+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)
	-- ①：自己主要阶段才能发动。这张卡变成里侧守备表示（1回合只有1次）。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"改变这张卡的表现形式"
	e2:SetCategory(CATEGORY_POSITION+CATEGORY_MSET)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTarget(s.postg)
	e2:SetOperation(s.posop)
	c:RegisterEffect(e2)
end
-- 定义过滤函数filter，筛选可变成里侧守备表示、或处于里侧表示、或处于表侧守备表示的怪兽
function s.filter(c)
	return c:IsCanTurnSet() or c:IsFacedown() or c:IsPosition(POS_FACEUP_DEFENSE)
end
-- 效果②的Target回调：处理对象转移校验、发动可行性检查并选择场上1只其他怪兽作为对象（注：chkc分支缺少自身排除）
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【缺陷 YGO304】对象转移校验if chkc then缺少chkc~=e:GetHandler()自身排除条件，与同函数chk==0及Duel.SelectTarget排除e:GetHandler()不一致，也违背卡文「以场上1只其他怪兽为对象」。遇到暗迁士等转移对象效果时可能将对象转移到本卡自身。应改为if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc~=e:GetHandler() and s.filter(chkc) end
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.filter(chkc) end
	-- 发动时检查双方怪兽区域是否存在至少1只除本卡自身外满足filter条件且可成为对象的怪兽
	if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,e:GetHandler()) end
	-- 向发动玩家显示「请选择效果的对象」的选择提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让发动玩家从双方怪兽区域选择1只除本卡自身外满足filter条件的怪兽作为效果对象
	Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,e:GetHandler())
end
-- 效果②的Operation回调：在对象仍与效果关联且为怪兽时，将其改为表侧攻击表示或里侧守备表示
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本连锁中指定的第一个对象怪兽tc
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and tc:IsType(TYPE_MONSTER) then
		if tc:IsPosition(POS_FACEUP_DEFENSE) then
			-- 当对象是表侧守备表示且可变成里侧守备表示时，弹窗询问是否将其变为里侧守备表示
			if tc:IsCanTurnSet() and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否把那只怪兽变成里侧守备表示？"
				-- 将表侧守备表示的对象怪兽变成里侧守备表示
				Duel.ChangePosition(tc,POS_FACEDOWN_DEFENSE)
			else
				-- 将表侧守备表示的对象怪兽变成表侧攻击表示
				Duel.ChangePosition(tc,POS_FACEUP_ATTACK)
			end
		elseif tc:IsCanTurnSet() then
			-- 对象可变成里侧守备表示（如表侧攻击表示）时，将其变成里侧守备表示
			Duel.ChangePosition(tc,POS_FACEDOWN_DEFENSE)
		elseif tc:IsFacedown() then
			-- 对象处于里侧表示时，将其变成表侧攻击表示
			Duel.ChangePosition(tc,POS_FACEUP_ATTACK)
		end
	end
end
-- 效果①的Target回调：检查本卡可变成里侧且本回合未用过此效果，注册单回合标识并设置表示形式变更操作信息
function s.postg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsCanTurnSet() and c:GetFlagEffect(id)==0 end
	c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET+RESET_PHASE+PHASE_END,0,1)
	-- 设置当前连锁对本卡自身执行改变表示形式（CATEGORY_POSITION）的操作信息
	Duel.SetOperationInfo(0,CATEGORY_POSITION,c,1,0,0)
end
-- 效果①的Operation回调：若本卡仍与效果关联且处于表侧表示，将其变成里侧守备表示
function s.posop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsFaceup() then
		-- 将本卡自身变成里侧守备表示
		Duel.ChangePosition(c,POS_FACEDOWN_DEFENSE)
	end
end
