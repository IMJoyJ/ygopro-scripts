--ピットナイト・フィル
-- 效果：
-- 效果怪兽2只
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡在连接怪兽所连接区特殊召唤的场合，以自己场上1只攻击力1500以下的怪兽为对象才能发动。这个回合，那只怪兽在同1次的战斗阶段中可以作2次攻击，那只怪兽用和对方怪兽的战斗给与对方的战斗伤害变成2倍。
-- ②：这张卡被战斗·效果破坏送去墓地的场合，下个回合的准备阶段才能发动。这张卡从墓地特殊召唤。
local s,id,o=GetID()
-- 初始化卡片效果：设置苏生限制、连接召唤手续（效果怪兽2只），并注册①效果e1（连接区特召成功时赋予2次攻击与对怪兽战斗伤害翻倍；存在漏写EFFECT_FLAG_CARD_TARGET及e2漏写SetReset的严重缺陷）、用于记录被破坏送墓回合的永续辅助效果e2与下回合准备阶段墓地苏生的②效果e3。
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 为这张卡添加连接召唤手续：需要2只（最少2、最多2）满足Card.IsType(TYPE_EFFECT)的怪兽作为素材。【注意 YGO318 缺陷】此处使用了通用谓词Card.IsType而非素材专用接口Card.IsLinkType；按ocgcore/card.cpp:643，get_link_type()在魔陷区会追加TYPE_MONSTER位，建议改用Card.IsLinkType以统一连接素材判定规范。
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsType,TYPE_EFFECT),2,2)
	-- 这个卡名的①的效果1回合1次。①：这张卡在连接怪兽所连接区特殊召唤的场合，以自己场上1只攻击力1500以下的怪兽为对象才能发动。（注意：此处漏写SetProperty(EFFECT_FLAG_CARD_TARGET)，详见第17行诊断。）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"2次攻击"
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.atkcon)
	-- 【真实严重缺陷 / YGO301】目标函数s.atktg调用了Duel.IsExistingTarget和Duel.SelectTarget取对象API，但e1漏掉了e1:SetProperty(EFFECT_FLAG_CARD_TARGET)。按ocgcore/libduel.cpp:3137与field.cpp:3506，缺少该标志会导致引擎不发送MSG_BECOME_TARGET、is_effect_target/Duel.CheckChainTarget恒返回FALSE，无法正确联动对象转移/对象相关连锁及取对象判定；应补充e1:SetProperty(EFFECT_FLAG_CARD_TARGET)。
	e1:SetTarget(s.atktg)
	e1:SetOperation(s.atkop)
	c:RegisterEffect(e1)
	-- 辅助记录（对应②触发前提）：这张卡被战斗·效果破坏送去墓地的场合，记录下个回合数并打上Flag标记（带EFFECT_FLAG_CANNOT_DISABLE确保被无效时也能正常记录）。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCode(EVENT_DESTROYED)
	e2:SetOperation(s.spreg)
	c:RegisterEffect(e2)
	-- 这个卡名的②的效果1回合1次。②：这张卡被战斗·效果破坏送去墓地的场合，下个回合的准备阶段才能发动。这张卡从墓地特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.spcon)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	e3:SetLabelObject(e2)
	c:RegisterEffect(e3)
end
-- ①效果的发动条件函数：收集自己与对方视角下所有处于连接状态的怪兽组并合并，判断这张卡（e:GetHandler()）是否在连接怪兽所连接区。
function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取以玩家tp视角下双方场上（参数1,1表示非零区域即LOCATION_MZONE）处于连接状态的卡片组lg1。
	local lg1=Duel.GetLinkedGroup(tp,1,1)
	-- 获取以对方1-tp视角下双方场上处于连接状态的卡片组lg2（再与lg1合并，覆盖双方连接箭头所指的怪兽区）。
	local lg2=Duel.GetLinkedGroup(1-tp,1,1)
	lg1:Merge(lg2)
	return lg1 and lg1:IsContains(e:GetHandler())
end
-- ①效果的对象过滤函数：筛选表侧表示且攻击力1500以下的怪兽。
function s.filter(c)
	return c:IsFaceup() and c:IsAttackBelow(1500)
end
-- ①效果的目标函数：校验己方场上存在可作为对象的攻击力1500以下表侧表示怪兽并让玩家选择1只设为对象（另见第50行aux.bpcon参数问题与e1缺少EFFECT_FLAG_CARD_TARGET缺陷）。
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.filter(chkc) end
	-- 检查能否发动①效果：调用aux.bpcon()并确认自己场上存在可成为对象的攻击力1500以下表侧表示怪兽。【关于 LUA105】aux.bpcon(e,tp,eg,ep,ev,re,r,rp)通常不解引用传入参数，传0参数在Lua运行时一般不会崩溃，但违反函数签名（至少1参数），规范写法应传入e,tp,eg,ep,ev,re,r,rp；另需注意Duel.IsAbleToEnterBP()检查的是当前回合玩家而非tp，对方回合特召时可能与实际进攻权不一致。
	if chk==0 then return aux.bpcon() and Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向玩家tp发送HINTMSG_FACEUP提示，指示选择表侧表示的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家tp从自己怪兽区选择1只满足s.filter的怪兽作为当前连锁的对象（但因e1缺少EFFECT_FLAG_CARD_TARGET，不会发送MSG_BECOME_TARGET且is_effect_target判定失效）。
	Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- ①效果的处理函数：取得对象怪兽tc，若其仍与本效果有联系且为表侧表示，则分别注册增加1次攻击次数（e1，有本回合重置）和与对方怪兽战斗时战伤翻倍（e2，严重漏写SetReset导致永久生效）两个单卡效果。
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本连锁选取的对象怪兽tc。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 这个回合，那只怪兽在同1次的战斗阶段中可以作2次攻击。（通过EFFECT_EXTRA_ATTACK=1并带RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END实现。）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EXTRA_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetValue(1)
		tc:RegisterEffect(e1)
		-- 那只怪兽用和对方怪兽的战斗给与对方的战斗伤害变成2倍。【脚本额外检出的严重真缺陷】e2完全漏写了e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)！卡文明确限定「这个回合」，缺少SetReset会导致伤害翻倍效果永久持续跨回合，且不按标准事件时机重置；必须在RegisterEffect前补充该SetReset。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_CHANGE_BATTLE_DAMAGE)
		e2:SetCondition(s.damcon)
		-- 设置e2的效果值为aux.ChangeBattleDamage(1,DOUBLE_DAMAGE)，使该怪兽对对方（相对参数1）造成的战斗伤害翻倍（仅在s.damcon判定存在战斗对象时生效）。
		e2:SetValue(aux.ChangeBattleDamage(1,DOUBLE_DAMAGE))
		tc:RegisterEffect(e2)
	end
end
-- e2（战伤翻倍）的适用条件函数：判断该怪兽存在战斗对象（即与对方怪兽进行战斗而非直接攻击）。
function s.damcon(e)
	return e:GetHandler():GetBattleTarget()~=nil
end
-- e2辅助效果的处理函数：若这张卡因效果破坏或战斗破坏（REASON_EFFECT+REASON_BATTLE）且当前位于墓地，则把Label设为当前回合数+1，并给予持续到下回合结束前的Flag标记。
function s.spreg(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if bit.band(r,REASON_EFFECT+REASON_BATTLE)~=0 and c:IsLocation(LOCATION_GRAVE) then
		-- 将e2的Label设为Duel.GetTurnCount()+1，记录应触发②效果的「下个回合」回合编号。
		e:SetLabel(Duel.GetTurnCount()+1)
		c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,2)
	end
end
-- ②效果的发动条件函数：校验当前回合数等于破坏时记录的下个回合数，且这张卡仍保有Flag标记（确保在破坏后的墓地中未中途移动重置）。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 比对当前回合数与e2保存的目标回合数（破坏回合+1），同时确认Flag标记仍存在。
	return e:GetLabelObject():GetLabel()==Duel.GetTurnCount() and e:GetHandler():GetFlagEffect(id)>0
end
-- ②效果的目标函数校验分支：检查自己怪兽区有空位，且墓地的这张卡可被本效果常规特殊召唤。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 判定自己主要/额外怪兽区是否至少有1个可用格子用于特殊召唤。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置操作信息：预计从当前位置特殊召唤1张确定的卡（墓地的这张卡自身）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	e:GetHandler():ResetFlagEffect(id)
end
-- ②效果的处理函数：确认这张卡仍与本效果有联系时，以表侧表示从墓地特殊召唤到自己场上。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将墓地的这张卡以表侧表示常规特殊召唤到自己场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
