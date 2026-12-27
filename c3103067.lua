--攻撃誘導アーマー
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：自己或者对方的怪兽的攻击宣言时，可以从以下效果选择1个发动。
-- ●那只攻击怪兽破坏。
-- ●以那只攻击怪兽以外的自己或者对方场上1只怪兽为对象才能发动。攻击对象转移为那只怪兽进行伤害计算。
function c3103067.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：自己或者对方的怪兽的攻击宣言时，可以从以下效果选择1个发动。●那只攻击怪兽破坏。●以那只攻击怪兽以外的自己或者对方场上1只怪兽为对象才能发动。攻击对象转移为那只怪兽进行伤害计算。【缺陷提示(YGO301)：未设置EFFECT_FLAG_CARD_TARGET，详见target绑定行】
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetCountLimit(1,3103067+EFFECT_COUNT_CODE_OATH)
	-- 【真实脚本缺陷/YGO301】目标函数c3103067.target在第2个选项（s==1）中调用了Duel.IsExistingTarget和Duel.SelectTarget进行取对象，但效果e1未设置EFFECT_FLAG_CARD_TARGET，也未在s==1分支内动态调用e:SetProperty(EFFECT_FLAG_CARD_TARGET)。经核实ocgcore源码，缺少该标志时不会发送MSG_BECOME_TARGET且check_chain_target会直接返回FALSE，导致取对象联动与对象抗性判定异常。应根据官方裁定（第1个选项不取对象、第2个选项取对象），在s==1分支设置EFFECT_FLAG_CARD_TARGET并在s==0分支清除为0。
	e1:SetTarget(c3103067.target)
	e1:SetOperation(c3103067.operation)
	c:RegisterEffect(e1)
end
-- ①效果的目标函数：在发动时让玩家从两个选项中选择1个（若场上无其他可成为对象的怪兽则强制选第1个），并按选项设置破坏信息或选择转移攻击对象的目标
function c3103067.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 获取当前正处于战斗中的攻击怪兽a与被攻击怪兽d
	local a,d=Duel.GetBattleMonster(0)
	local ad=Group.FromCards(a,d)
	local s=0
	-- 检查场上是否存在除攻击怪兽与当前被攻击怪兽以外、可以成为效果对象的其他怪兽
	local b=Duel.IsExistingTarget(nil,tp,LOCATION_MZONE,LOCATION_MZONE,1,ad)
	if b then
		-- 弹出选项让发动者选择：0=那只攻击怪兽破坏，1=攻击对象转移
		s=Duel.SelectOption(tp,aux.Stringid(3103067,0),aux.Stringid(3103067,1))  --"攻击怪兽破坏/攻击对象转移"
	end
	e:SetLabel(s)
	if s==0 then
		-- 选择第1个选项时，登记破坏操作信息：预计破坏攻击怪兽a
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,a,1,0,0)
	end
	if s==1 then
		-- 向自己弹出提示信息：请选择效果的对象
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
		-- 选择第2个选项时，让玩家选择场上1只排除战斗双方怪兽以外的怪兽作为对象（注：因e1与本分支均未设置EFFECT_FLAG_CARD_TARGET，此处取对象标志缺失）
		Duel.SelectTarget(tp,nil,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,ad)
	end
end
-- ①效果的处理函数：按发动时记录的选项，分别破坏攻击怪兽或让攻击怪兽对对象怪兽进行伤害计算
function c3103067.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取此次战斗的攻击怪兽
	local a=Duel.GetAttacker()
	if e:GetLabel()==0 then
		if a and a:IsRelateToBattle() then
			-- 若攻击怪兽仍与本次战斗关联，则以效果原因将其破坏
			Duel.Destroy(a,REASON_EFFECT)
		end
	end
	if e:GetLabel()==1 then
		-- 获取本连锁的第一个对象卡
		local tc=Duel.GetFirstTarget()
		if tc and tc:IsRelateToEffect(e) and a:IsAttackable() and not a:IsImmuneToEffect(e) then
			-- 令攻击怪兽与选中的对象怪兽直接进行伤害计算（攻击对象转移为该怪兽）
			Duel.CalculateDamage(a,tc)
		end
	end
end
