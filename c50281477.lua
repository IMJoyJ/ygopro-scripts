--ティスティナの瘴神
-- 效果：
-- 这张卡可以把对方场上1只里侧表示怪兽解放表侧表示上级召唤。
-- ①：通常召唤的这张卡的等级变成10星。
-- ②：这张卡从场上以外送去墓地的场合，以自己场上1只「提斯蒂娜」怪兽为对象才能发动。这个回合，自己只能用1只怪兽攻击，作为对象的怪兽在同1次的战斗阶段中可以作2次攻击。
local s,id,o=GetID()
-- 注册「提斯蒂娜之瘴神」的全部效果：e1解放对方里侧怪兽上级召唤手续、e2通常召唤后等级变10星、e3从场上以外送去墓地时赋予2次攻击及攻击限制
function s.initial_effect(c)
	-- 这张卡可以把对方场上1只里侧表示怪兽解放表侧表示上级召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"把对方场上1只里侧表示怪兽解放作上级召唤"
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SUMMON_PROC)
	-- 【诊断核实/YGO302】引擎级轻度无效写法：ocgcore 的 effect::is_available()（effect.cpp:64）仅在 EFFECT_TYPE_SINGLE 同时设置 EFFECT_FLAG_SINGLE_RANGE 时才检查 SetRange，因此此处 e1:SetRange(LOCATION_HAND) 本身不会生效；不过 EFFECT_SUMMON_PROC 仅在通常召唤检测流程（card.cpp:2726）中被调用，不会造成实际规则漏洞或崩溃，属于冗余范围设置
	e1:SetRange(LOCATION_HAND)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCondition(s.otcon)
	e1:SetOperation(s.otop)
	e1:SetValue(SUMMON_TYPE_ADVANCE)
	c:RegisterEffect(e1)
	-- ①：通常召唤的这张卡的等级变成10星。（通过 EFFECT_SUMMON_COST 在通常召唤时为自身注册等级变化效果实现）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_SUMMON_COST)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetOperation(s.lvop)
	c:RegisterEffect(e2)
	-- ②：这张卡从场上以外送去墓地的场合，以自己场上1只「提斯蒂娜」怪兽为对象才能发动。这个回合，自己只能用1只怪兽攻击，作为对象的怪兽在同1次的战斗阶段中可以作2次攻击。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"2次攻击"
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e3:SetCondition(s.dacon)
	e3:SetTarget(s.datg)
	e3:SetOperation(s.daop)
	c:RegisterEffect(e3)
end
-- 解放素材过滤函数：判断怪兽是否为里侧表示且控制者为对方
function s.tfilter(c,tp)
	return c:IsFacedown() and c:IsControler(1-tp)
end
-- 上级召唤手续条件函数：检查当前是否允许1只祭品上级召唤、对方场上存在可解放的里侧怪兽且自己怪兽区有空位
function s.otcon(e,c,minc)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 获取对方怪兽区所有可被解放的怪兽
	local g=Duel.GetMatchingGroup(Card.IsReleasable,tp,0,LOCATION_MZONE,nil)
	-- 要求最少所需祭品数<=1、对方存在可解放里侧怪兽且自己主要怪兽区有空位
	return minc<=1 and g:IsExists(s.tfilter,1,nil,tp) and Duel.GetMZoneCount(tp)>0
end
-- 上级召唤手续操作函数：选择对方场上1只可解放的里侧表示怪兽作为召唤素材并解放
function s.otop(e,tp,eg,ep,ev,re,r,rp,c)
	-- 获取对方怪兽区所有可被解放的怪兽
	local g1=Duel.GetMatchingGroup(Card.IsReleasable,tp,0,LOCATION_MZONE,nil)
	local g2=g1:Filter(s.tfilter,nil,tp)
	local sg=g2:Select(tp,1,1,nil)
	c:SetMaterial(sg)
	-- 将选中的对方里侧怪兽以祭品召唤素材原因解放
	Duel.Release(sg,REASON_MATERIAL+REASON_SUMMON)
end
-- 通常召唤代价处理函数（①效果）：为这张卡注册一个单卡范围的等级变成10星的永续效果
function s.lvop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- ①：通常召唤的这张卡的等级变成10星。（EFFECT_CHANGE_LEVEL=10，带 EFFECT_FLAG_SINGLE_RANGE 并限定怪兽区生效）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_CHANGE_LEVEL)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(10)
	e1:SetReset(RESET_EVENT+0xff0000)
	c:RegisterEffect(e1)
end
-- ②效果发动条件：这张卡送去墓地前的上一个位置不是场上（LOCATION_ONFIELD）
function s.dacon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return not c:IsPreviousLocation(LOCATION_ONFIELD)
end
-- ②效果取对象过滤函数：自己场上表侧表示的「提斯蒂娜」(0x1a4)怪兽、可成为效果对象且尚未拥有额外攻击效果
function s.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x1a4) and c:IsCanBeEffectTarget() and not c:IsHasEffect(EFFECT_EXTRA_ATTACK)
end
-- ②效果目标函数：检查当前处于可进入战斗阶段或战斗阶段中，并选择自己场上1只符合条件的「提斯蒂娜」怪兽作为对象
function s.datg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return s.filter(chkc) and chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) end
	-- 发动条件检查：判断 aux.bpcon 成立且自己怪兽区存在至少1只符合条件的「提斯蒂娜」怪兽
	if chk==0 then return aux.bpcon(e,tp,eg,ep,ev,re,r,rp) and Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 让自己在自己怪兽区选择1只符合条件的「提斯蒂娜」怪兽作为对象
	Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- ②效果处理函数：赋予对象怪兽本回合可作2次攻击，并注册玩家侧监听与攻击宣言限制效果使本回合只能用1只怪兽攻击
function s.daop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		-- 作为对象的怪兽在同1次的战斗阶段中可以作2次攻击。（赋予 EFFECT_EXTRA_ATTACK=1，回合结束时重置）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EXTRA_ATTACK)
		e1:SetValue(1)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 这个回合，自己只能用1只怪兽攻击。（注册监听效果 e2，在自己怪兽攻击宣言时记录其 FieldID 并传递给 e3）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e2:SetCode(EVENT_ATTACK_ANNOUNCE)
		e2:SetReset(RESET_PHASE+PHASE_END)
		e2:SetOperation(s.checkop)
		-- 将攻击宣言监听效果 e2 注册到玩家 tp 侧
		Duel.RegisterEffect(e2,tp)
		-- 这个回合，自己只能用1只怪兽攻击。（注册全局限制效果 e3 及辅助函数 checkop/atkcon/atktg：一旦有怪兽攻击宣言过，则其余 FieldID 不同的怪兽不能攻击宣言）
		local e3=Effect.CreateEffect(c)
		e3:SetType(EFFECT_TYPE_FIELD)
		e3:SetCode(EFFECT_CANNOT_ATTACK_ANNOUNCE)
		e3:SetTargetRange(LOCATION_MZONE,0)
		e3:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		e3:SetReset(RESET_PHASE+PHASE_END)
		e3:SetCondition(s.atkcon)
		e3:SetTarget(s.atktg)
		e2:SetLabelObject(e3)
		-- 将攻击宣言限制效果 e3 注册到玩家 tp 侧
		Duel.RegisterEffect(e3,tp)
	end
end
-- 攻击宣言监听回调：记录首次攻击宣言怪兽的 FieldID 到关联效果 e3 的 Label 中
function s.checkop(e,tp,eg,ep,ev,re,r,rp)
	local fid=eg:GetFirst():GetFieldID()
	e:GetLabelObject():SetLabel(fid)
end
-- 攻击限制生效条件：e3 的 Label 不为0（即本回合已有自己怪兽进行过攻击宣言）
function s.atkcon(e)
	return e:GetLabel()~=0
end
-- 攻击限制目标函数：仅允许与已记录 FieldID 相同的那只怪兽继续攻击宣言，禁止其他怪兽攻击
function s.atktg(e,c)
	return c:GetFieldID()~=e:GetLabel()
end
