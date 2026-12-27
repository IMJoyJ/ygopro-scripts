--ダブルトラップ
-- 效果：
-- 破坏场上表侧表示存在的含有（陷阱的效果无效化的效果）的1张卡。
function c3682106.initial_effect(c)
	-- 破坏场上表侧表示存在的含有（陷阱的效果无效化的效果）的1张卡。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c3682106.target)
	e1:SetOperation(c3682106.activate)
	c:RegisterEffect(e1)
end
c3682106.collection={
	[40867519]=true;[67750322]=true;[73551138]=true;[01953925]=true;[65403020]=true;
	[77585513]=true;[35803249]=true;[94568601]=true;[74841885]=true;[66235877]=true;
	[19312169]=true;[51452091]=true;[92408984]=true;[62892347]=true;[42868711]=true;
	[90464188]=true;[03370104]=true;[88989706]=true;[20529766]=true;[53347303]=true;
	[06150044]=true;[49868263]=true;[51447164]=true;[44155002]=true;[74593218]=true;
}
-- 筛选条件：表侧表示且卡号位于c3682106.collection（内置的含有“使陷阱效果无效”效果的卡片列表）中的卡。
function c3682106.filter(c)
	return c:IsFaceup() and c3682106.collection[c:GetCode()]
end
-- e1的目标函数：校验转对象合法性、发动条件并选择要破坏的表侧表示目标卡，同时登记破坏操作信息。
function c3682106.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实缺陷/YGO304】对象转移校验缺少自身排除（应写作 chkc~=e:GetHandler()），与同函数中 Duel.IsExistingTarget / Duel.SelectTarget 传入 e:GetHandler() 排除自身不一致；虽然正常情况下本卡卡号不在 c3682106.collection 内，但若卡名被效果改为列表中的卡名，暗迁士等转移对象效果可能将对象转移至正在发动的本卡自身。建议补充 chkc~=e:GetHandler()。
	if chkc then return chkc:IsOnField() and c3682106.filter(chkc) end
	-- 发动前提校验：检查双方场上（排除本卡自身）是否至少存在1张满足c3682106.filter且可成为效果对象的卡。
	if chk==0 then return Duel.IsExistingTarget(c3682106.filter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,e:GetHandler()) end
	-- 向发动玩家发送选择提示：“请选择要破坏的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 从双方场上（排除本卡自身）选择1张满足c3682106.filter的卡作为效果对象。
	local g=Duel.SelectTarget(tp,c3682106.filter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,e:GetHandler())
	-- 登记当前连锁的破坏操作信息：确定要破坏的对象为卡片组g中的1张卡。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- e1的处理函数：取得对象卡，若仍为表侧表示且与本效果仍有联系，则将其以效果破坏。
function c3682106.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的第1张对象卡。
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 以效果破坏原因（REASON_EFFECT）将目标卡tc破坏。
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
