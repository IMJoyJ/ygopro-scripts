--コンセントレイト
-- 效果：
-- ①：以自己场上1只表侧表示怪兽为对象才能发动。那只怪兽的攻击力直到回合结束时上升那个守备力数值。这张卡发动的回合，作为对象的怪兽以外的自己怪兽不能攻击。
function c20501450.initial_effect(c)
	-- ①：以自己场上1只表侧表示怪兽为对象才能发动。那只怪兽的攻击力直到回合结束时上升那个守备力数值。这张卡发动的回合，作为对象的怪兽以外的自己怪兽不能攻击。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(TIMING_DAMAGE_STEP)
	-- 限制发动条件：伤害步骤内仅限伤害计算前才能发动
	e1:SetCondition(aux.dscon)
	e1:SetCost(c20501450.cost)
	e1:SetTarget(c20501450.target)
	e1:SetOperation(c20501450.activate)
	c:RegisterEffect(e1)
	if not c20501450.global_check then
		c20501450.global_check=true
		c20501450[0]=0
		c20501450[1]=0
		-- 全局监听攻击宣言事件，记录本回合各玩家已宣言过攻击的怪兽数量与标记
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_ATTACK_ANNOUNCE)
		ge1:SetOperation(c20501450.checkop)
		-- 将全局攻击宣言监听效果注册到决斗中
		Duel.RegisterEffect(ge1,0)
		-- 全局监听抽卡阶段开始事件，每回合重置攻击计数
		local ge2=Effect.CreateEffect(c)
		ge2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge2:SetCode(EVENT_PHASE_START+PHASE_DRAW)
		ge2:SetOperation(c20501450.clear)
		-- 将全局回合重置效果注册到决斗中
		Duel.RegisterEffect(ge2,0)
	end
end
-- 攻击宣言记录操作：若该攻击怪兽本回合首次攻击，则增加对应玩家的计数并给该怪兽打上标记
function c20501450.checkop(e,tp,eg,ep,ev,re,r,rp)
	local tc=eg:GetFirst()
	if tc:GetFlagEffect(20501450)==0 then
		c20501450[ep]=c20501450[ep]+1
		tc:RegisterFlagEffect(20501450,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
	end
end
-- 每回合重置双方玩家的攻击计数为0
function c20501450.clear(e,tp,eg,ep,ev,re,r,rp)
	c20501450[0]=0
	c20501450[1]=0
end
-- 发动代价检查：确认本回合已宣言过攻击的己方怪兽少于2只（否则无法满足誓约限制）
function c20501450.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return c20501450[tp]<2 end
end
-- 过滤条件：筛选守备力在1以上且表侧表示的怪兽，若本回合已有其他己方怪兽攻击过则仅允许已攻击过的那只
function c20501450.filter(c,tp)
	return c:IsFaceup() and c:IsDefenseAbove(1) and (c20501450[tp]==0 or c:GetFlagEffect(20501450)~=0)
end
-- 目标检查与选择：选取自己场上1只表侧表示怪兽为对象并施加誓约限制（缺陷：if chkc then 分支漏写了 chkc:IsControler(tp)）
function c20501450.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷/YGO304】卡文明确限定「以自己场上1只表侧表示怪兽为对象」，chk==0 与 SelectTarget 也都限定了己方场（LOCATION_MZONE,0），但此处的对象转移校验漏写了 chkc:IsControler(tp)（filter 也不校验控制者）；当其他效果将对象转移至对方怪兽时（尤其己方本回合尚未攻击过），会非法允许以对方怪兽作为对象（应补充 chkc:IsControler(tp)）
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() and c20501450.filter(chkc,tp) end
	-- 检查自己场上是否存在符合条件且可成为对象的表侧表示怪兽
	if chk==0 then return Duel.IsExistingTarget(c20501450.filter,tp,LOCATION_MZONE,0,1,nil,tp) end
	-- 提示发动玩家选择表侧表示的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让发动玩家选择自己场上1只符合条件的表侧表示怪兽作为对象
	local g=Duel.SelectTarget(tp,c20501450.filter,tp,LOCATION_MZONE,0,1,1,nil,tp)
	-- 这张卡发动的回合，作为对象的怪兽以外的自己怪兽不能攻击。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_ATTACK)
	e1:SetProperty(EFFECT_FLAG_OATH)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(c20501450.ftarget)
	e1:SetLabel(g:GetFirst():GetFieldID())
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将誓约型不能攻击效果注册给发动玩家（持续至回合结束）
	Duel.RegisterEffect(e1,tp)
end
-- 誓约限制的目标过滤：使场ID与对象怪兽不同的自己怪兽全部不能攻击
function c20501450.ftarget(e,c)
	return e:GetLabel()~=c:GetFieldID()
end
-- 效果处理：若对象怪兽仍表侧表示且与本效果相关联，使其攻击力直到回合结束时上升自身当前守备力数值
function c20501450.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 那只怪兽的攻击力直到回合结束时上升那个守备力数值。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(tc:GetDefense())
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
