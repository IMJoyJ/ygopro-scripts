--魔轟神獣ガナシア
-- 效果：
-- ①：这张卡从手卡丢弃去墓地的场合发动。这张卡特殊召唤。这个效果特殊召唤的这张卡攻击力上升200，从场上离开的场合除外。
function c18282103.initial_effect(c)
	-- ①：这张卡从手卡丢弃去墓地的场合发动。这张卡特殊召唤。这个效果特殊召唤的这张卡攻击力上升200，从场上离开的场合除外。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(18282103,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_TO_GRAVE)
	e1:SetCondition(c18282103.spcon)
	e1:SetTarget(c18282103.sptg)
	e1:SetOperation(c18282103.spop)
	c:RegisterEffect(e1)
end
-- 效果①的发动条件函数：确认这张卡是从手卡丢弃（包含代价与效果丢弃）送去墓地的
function c18282103.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_HAND) and bit.band(r,REASON_DISCARD)~=0
end
-- 效果①的目标函数：必发效果始终可发动，并登记自身特殊召唤的操作信息
function c18282103.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置当前连锁包含“将这张卡特殊召唤”的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 效果①的处理函数：若仍与效果有关联则表侧特殊召唤自身，并赋予攻击力上升 200 与离场除外的效果（e1 存在 EFFECT_FLAG_CANNOT_DISABLE 及缺少 RESET_DISABLE 的缺陷，见 id 8）
function c18282103.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认这张卡仍与效果有关联，并以表侧表示特殊召唤自身成功
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 这个效果特殊召唤的这张卡攻击力上升200（缺陷：错误设置 EFFECT_FLAG_CANNOT_DISABLE 且缺少 RESET_DISABLE，见 id 8）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		-- 【真实缺陷/YGO401】官方 FAQ（cid=8557）明确记载：『この効果で特殊召喚したこのカードの効果が無効になった場合…「攻撃力が２００アップし」の効果の適用はなくなります』。当前脚本第 28 行错误设置了 EFFECT_FLAG_CANNOT_DISABLE（导致 ocgcore/effect.cpp:76 在被无效期间攻击力 +200 仍不失效），且第 29 行缺少 RESET_DISABLE（导致即便去掉标志，临时无效结束或「技能抽取」离场后 +200 仍会错误回弹）；应移除第 28 行的 EFFECT_FLAG_CANNOT_DISABLE 并把第 29 行改为 RESET_EVENT+RESETS_STANDARD+RESET_DISABLE
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(200)
		c:RegisterEffect(e1)
		-- 从场上离开的场合除外。（注：按官方裁定，离场除外状态仅在离开怪兽区/变为里侧表示时消失，被效果无效时仍适用，因此 e2 保留 EFFECT_FLAG_CANNOT_DISABLE 与 RESETS_REDIRECT 是正确的）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e2:SetReset(RESET_EVENT+RESETS_REDIRECT)
		e2:SetValue(LOCATION_REMOVED)
		c:RegisterEffect(e2,true)
	end
end
