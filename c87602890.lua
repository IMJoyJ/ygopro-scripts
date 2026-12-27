--轟雷帝ザボルグ
-- 效果：
-- 这张卡可以把1只上级召唤的怪兽解放作上级召唤。
-- ①：这张卡上级召唤的场合，以场上1只怪兽为对象发动。那只怪兽破坏。破坏的怪兽是光属性的场合，双方各自从自身的额外卡组把最多有那个原本的等级·阶级数量的卡尽可能送去墓地（这张卡把光属性怪兽解放作上级召唤的场合，送去墓地的对方的卡由自己来选）。
function c87602890.initial_effect(c)
	-- 这张卡可以把1只上级召唤的怪兽解放作上级召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(87602890,0))  --"把1只上级召唤的怪兽解放作上级召唤"
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SUMMON_PROC)
	e1:SetCondition(c87602890.otcon)
	e1:SetOperation(c87602890.otop)
	e1:SetValue(SUMMON_TYPE_ADVANCE)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_SET_PROC)
	c:RegisterEffect(e2)
	-- ①：这张卡上级召唤的场合，以场上1只怪兽为对象发动。那只怪兽破坏。破坏的怪兽是光属性的场合，双方各自从自身的额外卡组把最多有那个原本的等级·阶级数量的卡尽可能送去墓地
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(87602890,1))  --"怪兽破坏"
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCode(EVENT_SUMMON_SUCCESS)
	e3:SetCondition(c87602890.condition)
	e3:SetTarget(c87602890.target)
	e3:SetOperation(c87602890.operation)
	c:RegisterEffect(e3)
	-- （这张卡把光属性怪兽解放作上级召唤的场合，送去墓地的对方的卡由自己来选。）注册素材检查效果记录是否解放了光属性怪兽
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetCode(EFFECT_MATERIAL_CHECK)
	e4:SetValue(c87602890.valcheck)
	e4:SetLabelObject(e3)
	c:RegisterEffect(e4)
end
-- 过滤条件：通过上级召唤（SUMMON_TYPE_ADVANCE）登场的怪兽
function c87602890.otfilter(c)
	return c:IsSummonType(SUMMON_TYPE_ADVANCE)
end
-- 仅解放1只怪兽作上级召唤的规则条件检查（等级7以上、最少需解放1只以内且场上存在上级召唤过的怪兽可解放）
function c87602890.otcon(e,c,minc)
	if c==nil then return true end
	-- 获取双方场上所有通过上级召唤登场的怪兽组mg
	local mg=Duel.GetMatchingGroup(c87602890.otfilter,0,LOCATION_MZONE,LOCATION_MZONE,nil)
	-- 判断是否等级7以上、最少解放数<=1且能从mg中选择1只作为祭品
	return c:IsLevelAbove(7) and minc<=1 and Duel.CheckTribute(c,1,1,mg)
end
-- 仅解放1只上级召唤怪兽的召唤处理函数：选择祭品、记录素材并解放
function c87602890.otop(e,tp,eg,ep,ev,re,r,rp,c)
	-- 获取双方场上所有通过上级召唤登场的怪兽组mg
	local mg=Duel.GetMatchingGroup(c87602890.otfilter,0,LOCATION_MZONE,LOCATION_MZONE,nil)
	-- 让玩家tp从mg中选择1只上级召唤过的怪兽作为本卡的祭品
	local sg=Duel.SelectTribute(tp,c,1,1,mg)
	c:SetMaterial(sg)
	-- 以召唤与素材原因解放选中的祭品怪兽
	Duel.Release(sg,REASON_SUMMON+REASON_MATERIAL)
end
-- ①效果的发动条件：本卡是以通常上级召唤方式登场的
function c87602890.condition(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_ADVANCE)
end
-- ①效果的Target函数：校验转移对象并在双方怪兽区选取1只怪兽作为破坏对象
function c87602890.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) end
	if chk==0 then return true end
	-- 向控制者tp发送选择破坏对象的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让控制者tp从双方怪兽区选择1只怪兽作为破坏对象
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 设置当前连锁的操作信息：将选中的怪兽作为CATEGORY_DESTROY处理
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- ①效果的Operation函数：破坏对象怪兽，若破坏成功且为光属性则双方从额外卡组送墓对应数量卡片
function c87602890.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的破坏对象怪兽tc
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		-- 破坏tc；若破坏失败或被破坏前场上属性不是光属性则直接结束处理
		if Duel.Destroy(tc,REASON_EFFECT)==0 or bit.band(tc:GetPreviousAttributeOnField(),ATTRIBUTE_LIGHT)==0 then return end
		local lv=tc:GetOriginalLevel()
		if tc:IsType(TYPE_XYZ) then
			lv=tc:GetOriginalRank()
		end
		-- 向自己tp发送从额外卡组选择送墓卡片的提示信息
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
		-- 让控制者tp从自身额外卡组选择数量为lv的卡（尽可能选）
		local g1=Duel.SelectMatchingCard(tp,nil,tp,LOCATION_EXTRA,0,lv,lv,nil)
		-- 获取对方（0, LOCATION_EXTRA）的额外卡组卡片组tg
		local tg=Duel.GetFieldGroup(tp,0,LOCATION_EXTRA)
		if e:GetLabel()==1 then
			-- 若解放过光属性怪兽（label==1），向自己确认对方的额外卡组
			Duel.ConfirmCards(tp,tg)
			-- 向自己tp发送选择对方额外卡组送墓卡片的提示信息
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
			local g2=tg:Select(tp,lv,lv,nil)
			g1:Merge(g2)
		else
			-- 若未解放光属性怪兽，向对方1-tp发送选择额外卡组送墓卡片的提示信息
			Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
			local g2=tg:Select(1-tp,lv,lv,nil)
			g1:Merge(g2)
		end
		if g1:GetCount()>0 then
			-- 中断当前效果处理（Duel.BreakEffect），使后续额外卡组送墓与破坏视为不同时处理
			Duel.BreakEffect()
			-- 将选中的双方额外卡组卡片g1以效果原因送去墓地；【脚本缺陷 YGO402】e3 的 SetCategory 仅写了 CATEGORY_DESTROY 而未包含 CATEGORY_TOGRAVE，虽然送墓发生在破坏光属性怪兽这一条件分支中且发动时无法在 SetOperationInfo 中确定，但为符合规范并兼容连锁/分类检测，应在 SetCategory 中补充 CATEGORY_TOGRAVE
			Duel.SendtoGrave(g1,REASON_EFFECT)
		end
		if e:GetLabel()==1 then
			-- 若之前确认过对方的额外卡组（label==1），手动洗切对方额外卡组
			Duel.ShuffleExtra(1-tp)
		end
	end
end
-- 上级召唤素材检查回调：检查解放素材中是否包含光属性怪兽，并通过SetLabel记录到e3
function c87602890.valcheck(e,c)
	local g=c:GetMaterial()
	if g:IsExists(Card.IsAttribute,1,nil,ATTRIBUTE_LIGHT) then
		e:GetLabelObject():SetLabel(1)
	else
		e:GetLabelObject():SetLabel(0)
	end
end
