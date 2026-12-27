--御巫の水舞踏
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：装备怪兽不会被效果破坏。
-- ②：自己主要阶段才能发动。原本卡名和装备怪兽不同的1只「御巫」怪兽从手卡·卡组特殊召唤，这张卡给那只怪兽装备。那之后，这张卡装备过的怪兽回到手卡。
function c43527730.initial_effect(c)
	-- 对应卡片效果：①：装备怪兽不会被效果破坏。/ 装备魔法发动效果（将这张卡作为装备卡装备给场上1只表侧表示怪兽）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetTarget(c43527730.target)
	e1:SetOperation(c43527730.activate)
	c:RegisterEffect(e1)
	-- 装备对象限制：允许装备到场上任意表侧表示怪兽（SetValue(1)表示无特定筛选限制）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_EQUIP_LIMIT)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	-- ①：装备怪兽不会被效果破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_EQUIP)
	e3:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e3:SetValue(1)
	c:RegisterEffect(e3)
	-- 这个卡名的②的效果1回合只能使用1次。②：自己主要阶段才能发动。原本卡名和装备怪兽不同的1只「御巫」怪兽从手卡·卡组特殊召唤，这张卡给那只怪兽装备。那之后，这张卡装备过的怪兽回到手卡。
	local e4=Effect.CreateEffect(c)
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCountLimit(1,43527730)
	e4:SetTarget(c43527730.sptg)
	e4:SetOperation(c43527730.spop)
	c:RegisterEffect(e4)
end
-- 发动效果的目标与发动条件检查：取场上1只表侧表示怪兽为装备对象
function c43527730.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
	-- 发动条件检查：确认双方怪兽区至少存在1只表侧表示怪兽作为可取对象
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向发动玩家提示选择要装备的目标怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让发动玩家从双方怪兽区选择1只表侧表示怪兽作为本次连锁的对象
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 登记本次连锁的装备操作信息（将自身装备给对象怪兽）
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 发动效果的处理：将这张卡装备给选定的表侧表示怪兽
function c43527730.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if e:GetHandler():IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 在自身与对象怪兽仍和效果相关联且对象为表侧表示时，执行将这张卡装备给对象怪兽的处理
		Duel.Equip(tp,e:GetHandler(),tc)
	end
end
-- ②效果的特殊召唤怪兽筛选：属于「御巫」(0x18d)字段、规则上原本卡名与指定卡号不同、且能被特殊召唤的怪兽
function c43527730.spfilter(c,e,tp,code)
	return c:IsSetCard(0x18d) and not c:IsOriginalCodeRule(code) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的发动检查与操作信息登记：确认有空怪兽区且手卡·卡组存在符合条件的「御巫」怪兽（注：若此时GetEquipTarget()为nil，ec:GetOriginalCodeRule()也会触发nil报错）
function c43527730.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local ec=e:GetHandler():GetEquipTarget()
	-- 检查自己怪兽区是否至少有1个空位可供特殊召唤
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查手卡·卡组是否存在原本卡名与当前装备怪兽不同的可特殊召唤「御巫」怪兽（注：未先判空ec）
		and Duel.IsExistingMatchingCard(c43527730.spfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil,e,tp,ec:GetOriginalCodeRule()) end
	-- 登记从手卡·卡组特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK)
	-- 登记将原装备怪兽ec返回手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,ec,1,0,0)
end
-- ②效果的处理函数：特殊召唤符合条件的「御巫」怪兽并将自身改装备给它，那之后将原装备怪兽弹回手卡【存在真实脚本缺陷：未判空ec就调用ec:GetOriginalCodeRule()】
function c43527730.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ec=e:GetHandler():GetEquipTarget()
	-- 处理时若自己怪兽区没有空位则直接中止效果处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向发动玩家提示选择要特殊召唤的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 【真实脚本缺陷 / YGO330】从手卡·卡组选择1只满足spfilter的「御巫」怪兽；缺陷在于前文未校验c:IsRelateToEffect(e)或ec是否为nil就直接调用ec:GetOriginalCodeRule()，若②效果发动后被旋风等连锁破坏或失去装备对象导致ec为nil，将在此处直接触发Lua运行时nil索引崩溃，而后文第74行的if ec then根本来不及生效；应在此前加上if not ec then return end（并视需要检查关联性）
	local g=Duel.SelectMatchingCard(tp,c43527730.spfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil,e,tp,ec:GetOriginalCodeRule())
	local tc=g:GetFirst()
	-- 暂时关闭卡片自爆检查，防止改装备过程中这张卡因暂时无装备对象而被规则自毁
	Duel.DisableSelfDestroyCheck()
	-- 若成功特殊召唤选中的怪兽tc且成功将自身装备给tc，则进入后续装备限制重置与弹回原怪兽流程
	if tc and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)~=0 and Duel.Equip(tp,c,tc) then
		-- 为改装备后的这张卡重新注册装备对象限制，使其只能装备给新特殊召唤的怪兽tc（e:GetOwner()==c）
		local e1=Effect.CreateEffect(tc)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EQUIP_LIMIT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(c43527730.eqlimit)
		c:RegisterEffect(e1)
		if ec then
			-- 中断当前效果处理，使改装备与之后原装备怪兽回手卡视为不同时处理（会影响时点判定）
			Duel.BreakEffect()
			-- 将这张卡原本装备过的怪兽ec以效果原因返回持有者手卡
			Duel.SendtoHand(ec,nil,REASON_EFFECT)
		end
	end
	-- 恢复卡片的正常自爆检查
	Duel.DisableSelfDestroyCheck(false)
end
-- 新装备限制的判定函数：仅当被检查卡片c与该效果的Owner（新特殊召唤的怪兽tc）相同时返回true
function c43527730.eqlimit(e,c)
	return e:GetOwner()==c
end
