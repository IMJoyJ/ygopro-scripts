--バーサーク・デーモン
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：以包含恶魔族怪兽的自己场上最多2只表侧表示怪兽为对象才能发动。这张卡从手卡特殊召唤，作为对象的怪兽破坏。
-- ②：这张卡的①的效果破坏怪兽时，以那个数量的对方场上的表侧表示怪兽为对象才能发动。这张卡的攻击力直到下次的自己回合的结束时上升作为对象的怪兽的原本攻击力的合计数值。
local s,id,o=GetID()
-- 注册狂战恶魔的①（手卡起动特召并破坏自己场上表侧表示怪兽）与②（①破坏怪兽时诱发选发取对象上升自身攻击力）两个效果
function s.initial_effect(c)
	-- 这个卡名的①的效果1回合只能使用1次。①：以包含恶魔族怪兽的自己场上最多2只表侧表示怪兽为对象才能发动。这张卡从手卡特殊召唤，作为对象的怪兽破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"这张卡特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡的①的效果破坏怪兽时，以那个数量的对方场上的表侧表示怪兽为对象才能发动。这张卡的攻击力直到下次的自己回合的结束时上升作为对象的怪兽的原本攻击力的合计数值。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"攻击力上升"
	-- 【真缺陷/YGO402】此处 SetCategory 多声明了 CATEGORY_DAMAGE，但卡文②及 s.atktg/s.atkop 均无任何伤害效果，属多余/模板残留分类，会影响检测伤害效果的连锁判定（如伤害反制卡可能错误响应）；应删去 +CATEGORY_DAMAGE。
	e2:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DAMAGE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_CUSTOM+id)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(s.atkcon)
	e2:SetTarget(s.atktg)
	e2:SetOperation(s.atkop)
	c:RegisterEffect(e2)
end
-- 过滤函数：筛选表侧表示且能成为该效果对象的怪兽
function s.cfilter(c,e)
	return c:IsFaceup() and c:IsCanBeEffectTarget(e)
end
-- 子组校验函数：确保所选对象中至少包含1只恶魔族怪兽
function s.fselect(g)
	return g:IsExists(Card.IsRace,1,nil,RACE_FIEND)
end
-- ①效果的目标判定函数：阻止重复对象校验，收集自己场上可取对象的表侧怪兽，检查怪兽区空位、自身可特召且存在含恶魔族的1~2只合法组合
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 获取自己场上满足 s.cfilter 条件的全部表侧怪兽组
	local rg=Duel.GetMatchingGroup(s.cfilter,tp,LOCATION_MZONE,0,nil,e)
	-- 检查自己主要怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) and rg:CheckSubGroup(s.fselect,1,2) end
	-- 向发动玩家发送提示信息：请选择效果的对象
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	local sg=rg:SelectSubGroup(tp,s.fselect,false,1,2)
	-- 将选中的1~2只怪兽设为本次连锁的对象
	Duel.SetTargetCard(sg)
	-- 设置操作信息：预计从手卡特殊召唤自身（注：此处未同时设置 CATEGORY_DESTROY 的 SetOperationInfo）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果的处理函数：确认自身仍与效果相关后从手卡特召，若成功则破坏对象怪兽，若有实际破坏则触发自定义事件 EVENT_CUSTOM+id 供②连锁响应
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁中仍与本次效果相关的全部对象怪兽
	local tg=Duel.GetTargetsRelateToChain()
	-- 若自身仍与效果相关，则尝试以表侧表示特殊召唤自身到自己场上
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
		-- 破坏仍相关的对象怪兽组并记录实际破坏数量 dt
		local dt=Duel.Destroy(tg,REASON_EFFECT)
		if dt>0 then
			-- 若破坏数量大于0，触发自定义事件 EVENT_CUSTOM+id 并通过 ev 传入破坏数量 dt（注：此处第3参数误传了外层 re 而非当前效果 e，因①为起动效果时 re 为 nil，虽 s.atkcon 未检查 re 但不够规范）
			Duel.RaiseEvent(c,EVENT_CUSTOM+id,re,r,tp,ep,dt)
		end
	end
end
-- ②效果的发动条件：确认事件发起玩家为自己且事件卡片组包含这张卡自身
function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
	return tp==rp and eg and eg:IsContains(e:GetHandler())
end
-- 过滤函数：筛选表侧表示且原本攻击力大于0的怪兽（与官方FAQ一致）
function s.atkfilter(c)
	return c:IsFaceup() and c:GetBaseAttack()>0
end
-- ②效果的目标函数：按①实际破坏的数量 ev 从对方场上选择等量满足 s.atkfilter 的表侧怪兽为对象
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and s.atkfilter(chkc) end
	-- 发动条件检查：对方场上是否存在至少 ev 只可成为对象的原本攻击力大于0的表侧怪兽
	if chk==0 then return Duel.IsExistingTarget(s.atkfilter,tp,0,LOCATION_MZONE,ev,nil) end
	-- 向发动玩家发送提示信息：请选择效果的对象
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让玩家从对方场上恰好选择 ev 只满足条件的表侧怪兽作为对象
	Duel.SelectTarget(tp,s.atkfilter,tp,0,LOCATION_MZONE,ev,ev,nil)
end
-- ②效果的处理函数：计算对象怪兽的原本攻击力合计，若自身仍在场且表侧则赋予上升攻击力的自身单一效果（注：第76行存在缺少 RESET_DISABLE 与重置时机错误的双重缺陷）
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁中仍与本次效果相关的对象怪兽组
	local tg=Duel.GetTargetsRelateToChain()
	local atk=tg:GetSum(Card.GetBaseAttack)
	if c:IsRelateToEffect(e) and c:IsFaceup() then
		-- 这张卡的攻击力直到下次的自己回合的结束时上升作为对象的怪兽的原本攻击力的合计数值。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		-- 【真缺陷/YGO401+持续时间错误】此处存在两处缺陷：1) 按官方 FAQ 及 FAQ 18191，自身效果被无效化时该攻击力上升应失效，缺少 +RESET_DISABLE 会导致临时无效（如无限泡影/技能抽取离场）结束后攻击力错误回弹；2) 卡文为“直到下次的自己回合的结束时”，此处仅写 RESET_PHASE+PHASE_END 会在当回合结束时提前重置（应改为 RESET_PHASE+PHASE_END+RESET_SELF_TURN,2）。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetValue(atk)
		c:RegisterEffect(e1)
	end
end
