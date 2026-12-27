--セイヴァー・アブソープション
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：可以以自己场上1只「星尘龙」或者有那个卡名记述的同调怪兽为对象，从以下效果选择1个发动。
-- ●选对方场上1只表侧表示怪兽，那只怪兽当作装备卡使用给作为对象的自己怪兽装备。
-- ●这个回合，作为对象的怪兽可以直接攻击。
-- ●这个回合，每次作为对象的怪兽战斗破坏对方怪兽，给与对方那只破坏的怪兽的原本攻击力数值的伤害。
function c63144961.initial_effect(c)
	-- 为这张卡注册卡名记述列表，记录本卡文本中记述有「星尘龙」（44508094）
	aux.AddCodeList(c,44508094)
	-- ①：可以以自己场上1只「星尘龙」或者有那个卡名记述的同调怪兽为对象，从以下效果选择1个发动。这个卡名的卡在1回合只能发动1张。（通过SetCountLimit+EFFECT_COUNT_CODE_OATH实现1回合1张发动限制）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,63144961+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(c63144961.target)
	e1:SetOperation(c63144961.activate)
	c:RegisterEffect(e1)
end
-- 定义取对象过滤函数filter：表侧表示的「星尘龙」，或文本记述有「星尘龙」的同调怪兽
function c63144961.filter(c)
	-- 判断怪兽是否为表侧表示，且卡名为「星尘龙」（44508094）或属于同调怪兽并记述有「星尘龙」
	return c:IsFaceup() and (c:IsCode(44508094) or c:IsType(TYPE_SYNCHRO) and aux.IsCodeListed(c,44508094))
end
-- 定义装备过滤函数eqfilter：表侧表示且可以变更控制权的怪兽
function c63144961.eqfilter(c)
	return c:IsFaceup() and c:IsAbleToChangeControler()
end
-- 定义直接攻击过滤函数dafilter：满足filter条件且当前不具有可以直接攻击效果（EFFECT_DIRECT_ATTACK）的怪兽
function c63144961.dafilter(c)
	return c63144961.filter(c) and not c:IsHasEffect(EFFECT_DIRECT_ATTACK)
end
-- 发动时与对象转移时的目标检测函数target，计算三个选项b1/b2/b3的可选状态并选择1个对象与效果；注意chkc分支缺少chkc:IsControler(tp)校验（卡文限定自己场上），被转移对象时可能误允许选到对方场上的怪兽
function c63144961.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c63144961.filter(chkc) end
	-- 检查己方魔法与陷阱区域是否有空位，用于选项1（装备对方怪兽）的前置条件b1
	local b1=Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查对方怪兽区域是否存在至少1只满足eqfilter（表侧表示且可变更控制权）的怪兽
		and Duel.IsExistingMatchingCard(c63144961.eqfilter,tp,0,LOCATION_MZONE,1,nil)
	-- 检查当前是否处于可以进入战斗阶段或正处于战斗阶段的时点（aux.bpcon），作为选项2（直接攻击）的条件之一
	local b2=aux.bpcon(e,tp,eg,ep,ev,re,r,rp)
		-- 检查自己场上是否存在至少1只满足dafilter（未获得直接攻击能力）且可成为对象的怪兽
		and Duel.IsExistingTarget(c63144961.dafilter,tp,LOCATION_MZONE,0,1,nil)
	-- 检查当前是否满足aux.bpcon（可进入或正处于战斗阶段），作为选项3（战斗破坏给与伤害）的条件b3
	local b3=aux.bpcon(e,tp,eg,ep,ev,re,r,rp)
	if chk==0 then return (b1 or b2 or b3)
		-- 发动合法性检查：b1/b2/b3至少满足其一，且自己场上存在至少1只满足filter并可成为对象的怪兽
		and Duel.IsExistingTarget(c63144961.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向玩家发送提示消息：请选择效果的对象
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 从自己场上选择1只满足filter的怪兽作为这张卡发动的对象
	local g=Duel.SelectTarget(tp,c63144961.filter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 在选定对象后重新计算b2：仅当满足aux.bpcon且所选对象本身尚未拥有直接攻击效果时，才提供选项2
	b2=aux.bpcon(e,tp,eg,ep,ev,re,r,rp) and not g:GetFirst():IsHasEffect(EFFECT_DIRECT_ATTACK)
	local off=1
	local ops={}
	local opval={}
	if b1 then
		ops[off]=aux.Stringid(63144961,0)  --"装备对方怪兽"
		opval[off-1]=0
		off=off+1
	end
	if b2 then
		ops[off]=aux.Stringid(63144961,1)  --"可以直接攻击"
		opval[off-1]=1
		off=off+1
	end
	if b3 then
		ops[off]=aux.Stringid(63144961,2)  --"战斗破坏时给与伤害"
		opval[off-1]=2
		off=off+1
	end
	-- 向玩家发送提示消息：请选择要发动的效果
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EFFECT)  --"请选择要发动的效果"
	-- 让玩家从动态生成的可用选项列表ops中选择要发动的效果索引
	local sel=Duel.SelectOption(tp,table.unpack(ops))
	local op=opval[sel]
	e:SetLabel(op)
end
-- 效果处理函数activate：若对象仍表侧表示且与本效果有关联，则按e:GetLabel()执行装备、赋予直接攻击或注册战斗破坏烧血效果
function c63144961.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的对象怪兽tc
	local tc=Duel.GetFirstTarget()
	if tc:IsFacedown() or not tc:IsRelateToEffect(e) then return end
	local op=e:GetLabel()
	if op==0 then
		-- 处理选项0前再次检查自己魔法与陷阱区域是否仍有空位
		if Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
			-- 向玩家发送提示消息：请选择要装备的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
			-- 从对方场上选择1只满足eqfilter（表侧表示且可变更控制权）的怪兽
			local g=Duel.SelectMatchingCard(tp,c63144961.eqfilter,tp,0,LOCATION_MZONE,1,1,nil)
			local ec=g:GetFirst()
			if ec then
				-- 将选中的对方怪兽ec作为自己的装备卡装备给对象怪兽tc，若装备失败则中止处理
				if not Duel.Equip(tp,ec,tc) then return end
				-- ●选对方场上1只表侧表示怪兽，那只怪兽当作装备卡使用给作为对象的自己怪兽装备。（为装备卡ec注册不可被无效的EFFECT_EQUIP_LIMIT，限定只能装备给tc）
				local e1=Effect.CreateEffect(c)
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetCode(EFFECT_EQUIP_LIMIT)
				e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
				e1:SetLabelObject(tc)
				e1:SetValue(c63144961.eqlimit)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD)
				ec:RegisterEffect(e1)
			end
		end
	elseif op==1 then
		-- ●这个回合，作为对象的怪兽可以直接攻击。（为tc赋予持续至回合结束的EFFECT_DIRECT_ATTACK）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DIRECT_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	else
		tc:RegisterFlagEffect(63144961,RESET_EVENT+RESETS_STANDARD,0,1,tc:GetFieldID())
		-- ●这个回合，每次作为对象的怪兽战斗破坏对方怪兽，给与对方那只破坏的怪兽的原本攻击力数值的伤害。（通过在tc上登记带FieldID的标记并注册全局连续效果damcon/damop实现）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_BATTLE_DESTROYING)
		-- 【静态诊断 YGO334 - 真实写法缺陷（无实质运行bug）】此处注册的是全局场地效果（Duel.RegisterEffect），引擎只响应 RESET_PHASE / RESET_CHAIN，RESET_EVENT+RESETS_STANDARD 会被完全忽略。虽然依赖 tc 上的 FlagEffect+FieldID 校验及 RESET_PHASE+PHASE_END 不会引发误触发，但规范写法应简化为 e1:SetReset(RESET_PHASE+PHASE_END)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetLabelObject(tc)
		e1:SetCondition(c63144961.damcon)
		e1:SetOperation(c63144961.damop)
		-- 在己方场地注册持续到回合结束的全局连续效果e1，用于监听tc战斗破坏对方怪兽的时点
		Duel.RegisterEffect(e1,tp)
	end
end
-- 装备限制回调函数eqlimit：仅允许装备给e:GetLabelObject()所记录的怪兽tc
function c63144961.eqlimit(e,c)
	return c==e:GetLabelObject()
end
-- 烧血效果触发条件damcon：校验tc仍持有相同FieldID的标记、tc是本次事件中战破怪兽的一方、仍与战斗关联且被破坏怪兽原控制者为对方
function c63144961.damcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	local fid=tc:GetFlagEffectLabel(63144961)
	local bc=tc:GetBattleTarget()
	return fid and fid==tc:GetFieldID() and tc==eg:GetFirst() and tc:IsRelateToBattle() and bc and bc:GetPreviousControler()==1-tp
end
-- 烧血效果处理damop：获取被战斗破坏的怪兽bc并取其原本攻击力，若大于0则提示卡片动画并给与对方该数值的效果伤害
function c63144961.damop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	local bc=tc:GetBattleTarget()
	if not bc then return end
	local dam=bc:GetBaseAttack()
	if dam>0 then
		-- 手动显示本卡（63144961）发动的卡片提示动画
		Duel.Hint(HINT_CARD,0,63144961)
		-- 以效果伤害（REASON_EFFECT）给与对方等于被破坏怪兽原本攻击力数值的伤害
		Duel.Damage(1-tp,dam,REASON_EFFECT)
	end
end
