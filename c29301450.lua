--S：Pリトルナイト
-- 效果：
-- 效果怪兽2只
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡用融合·同调·超量·连接怪兽的其中任意种为素材作连接召唤的场合，以自己或对方的场上·墓地1张卡为对象才能发动。那张卡除外。这个回合，自己怪兽不能直接攻击。
-- ②：对方的效果发动时，以包含自己场上的怪兽的场上2只表侧表示怪兽为对象才能发动。那2只怪兽直到结束阶段除外。
local s,id,o=GetID()
-- 初始化卡片脚本，开启苏生限制、添加连接召唤手续，并注册①连接召唤成功时除外1张卡的效果e1、素材检查效果e2以及②对方效果发动时暂时除外2只怪兽的诱发即时效果e3
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 【脚本缺陷 YGO318】声明连接召唤手续（效果怪兽2只），但素材过滤使用了通用谓词 Card.IsType 而非素材专用接口 Card.IsLinkType。核实 ocgcore（card.cpp 第643-647行），Card.IsLinkType 在卡片位于魔陷区（LOCATION_SZONE）时会返回 data.type | TYPE_MONSTER，从而让在魔陷区被允许作连接素材的效果怪兽仍能正确匹配 TYPE_EFFECT；而 Card.IsType 只读取当前 get_type()，会将其误判为非效果怪兽导致漏选。正确写法：将 Card.IsType 替换为 Card.IsLinkType。
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsType,TYPE_EFFECT),2,2)
	-- 这个卡名的①②的效果1回合各能使用1次。①：这张卡用融合·同调·超量·连接怪兽的其中任意种为素材作连接召唤的场合，以自己或对方的场上·墓地1张卡为对象才能发动。那张卡除外。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e1:SetCondition(s.srmcon)
	e1:SetTarget(s.srmtg)
	e1:SetOperation(s.srmop)
	c:RegisterEffect(e1)
	-- 注册连接素材检查效果（EFFECT_MATERIAL_CHECK），用于在连接召唤时检测是否使用了融合·同调·超量·连接怪兽作为素材并将结果写入e1的Label
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_MATERIAL_CHECK)
	e2:SetLabelObject(e1)
	e2:SetValue(s.mchk)
	c:RegisterEffect(e2)
	-- 这个卡名的①②的效果1回合各能使用1次。②：对方的效果发动时，以包含自己场上的怪兽的场上2只表侧表示怪兽为对象才能发动。那2只怪兽直到结束阶段除外。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_REMOVE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+o)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCondition(s.drmcon)
	e3:SetTarget(s.drmtg)
	e3:SetOperation(s.drmop)
	c:RegisterEffect(e3)
end
-- 定义①效果的发动条件：确认此卡是连接召唤出场，且素材检查标记e:GetLabel()==1（曾使用融合·同调·超量·连接怪兽作为素材）
function s.srmcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsSummonType(SUMMON_TYPE_LINK) and e:GetLabel()==1
end
-- 定义①效果的发动检查与对象选择：确认双方场上·墓地存在可除外的卡，优先从场上选取1张作为对象并登记除外操作信息
function s.srmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE+LOCATION_ONFIELD) and chkc:IsAbleToRemove() end
	-- 检查双方场上·墓地是否存在至少1张可以被除外的卡
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToRemove,tp,LOCATION_GRAVE+LOCATION_ONFIELD,LOCATION_GRAVE+LOCATION_ONFIELD,1,nil) end
	-- 向自己发送选择要除外卡片的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 调用aux.SelectTargetFromFieldFirst优先从双方场上选择1张可除外的卡作为对象，场上无目标时再从墓地选择
	local g=aux.SelectTargetFromFieldFirst(tp,Card.IsAbleToRemove,tp,LOCATION_GRAVE+LOCATION_ONFIELD,LOCATION_GRAVE+LOCATION_ONFIELD,1,1,nil)
	-- 登记当前连锁的除外操作信息（对象为所选的1张卡）
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
end
-- 定义①效果的处理逻辑：若对象仍与效果关联则将其表侧表示除外，并赋予自己场上怪兽本回合不能直接攻击的限制
function s.srmop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象卡
	local tc=Duel.GetFirstTarget()
	-- 若对象仍与当前效果关联，则将其以效果原因表侧表示除外
	if tc:IsRelateToEffect(e) then Duel.Remove(tc,POS_FACEUP,REASON_EFFECT) end
	-- 这个回合，自己怪兽不能直接攻击。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_DIRECT_ATTACK)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 向自己注册直到回合结束时自己怪兽不能直接攻击的场上效果
	Duel.RegisterEffect(e1,tp)
end
-- 定义素材检查回调函数：若连接召唤素材中存在至少1只融合·同调·超量·连接怪兽，则将e1的Label设为1，否则设为0
function s.mchk(e,c)
	if c:GetMaterial():IsExists(Card.IsType,1,nil,TYPE_FUSION+TYPE_SYNCHRO+TYPE_XYZ+TYPE_LINK) then
		e:GetLabelObject():SetLabel(1)
	else e:GetLabelObject():SetLabel(0) end
end
-- 定义②效果的发动条件：确认当前连锁发动效果的玩家为对方(1-tp)
function s.drmcon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp
end
-- 定义②效果的第一对象过滤条件：自己场上表侧表示且可除外的怪兽，并确认排除它后双方场上仍存在另一只可除外的表侧表示怪兽
function s.cfilter1(c,tp)
	return c:IsFaceup() and c:IsAbleToRemove()
		-- 检查排除当前卡c后双方场上是否仍存在至少1只满足s.cfilter2的可取对象怪兽
		and Duel.IsExistingTarget(s.cfilter2,tp,LOCATION_MZONE,LOCATION_MZONE,1,c)
end
-- 定义②效果的第二对象过滤条件：表侧表示且可以被除外的怪兽
function s.cfilter2(c)
	return c:IsFaceup() and c:IsAbleToRemove()
end
-- 定义②效果的发动检查与双对象选择：先选自己场上1只符合条件的怪兽，再从双方场上选另一只符合条件的怪兽，合并为对象并登记除外信息
function s.drmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 发动检查：确认自己怪兽区是否存在满足s.cfilter1条件的怪兽（即连同另一只怪兽可凑齐2个合法对象）
	if chk==0 then return Duel.IsExistingTarget(s.cfilter1,tp,LOCATION_MZONE,0,1,nil,tp) end
	-- 向自己发送选择第1只要除外怪兽的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家从自己场上选择1只满足s.cfilter1的表侧表示怪兽作为第1个对象
	local g=Duel.SelectTarget(tp,s.cfilter1,tp,LOCATION_MZONE,0,1,1,nil,tp)
	-- 向自己发送选择第2只要除外怪兽的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家从双方场上（排除第1个对象）选择1只满足s.cfilter2的表侧表示怪兽作为第2个对象
	local g2=Duel.SelectTarget(tp,s.cfilter2,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,g)
	g:Merge(g2)
	-- 登记当前连锁的除外操作信息（对象为所选的2只怪兽）
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,2,0,0)
end
-- 定义②效果的处理逻辑：确认2个对象仍与连锁关联且均可除外后，将其暂时除外并确保至少有1只进入除外区
function s.drmop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁仍有效关联且可被除外的对象怪兽组
	local g=Duel.GetTargetsRelateToChain():Filter(Card.IsAbleToRemove,nil)
	-- 若有效对象不足2只，或暂时除外操作失败，则中断后续归还效果的注册
	if #g~=2 or Duel.Remove(g,0,REASON_EFFECT+REASON_TEMPORARY)==0
			or not g:IsExists(Card.IsLocation,1,nil,LOCATION_REMOVED) then return end
	-- 从实际被除外的卡片组中筛选出当前位于除外区的怪兽
	local og=Duel.GetOperatedGroup():Filter(Card.IsLocation,nil,LOCATION_REMOVED)
	local c=e:GetHandler()
	local fid=c:GetFieldID()
	-- 遍历这些被暂时除外的怪兽，逐一打上带本卡FieldID与回合结束重置的flag标记
	for tc in aux.Next(og) do
		tc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1,fid)
	end
	og:KeepAlive()
	-- 那2只怪兽直到结束阶段除外。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_PHASE+PHASE_END)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetLabel(fid)
	e1:SetLabelObject(og)
	e1:SetCountLimit(1)
	e1:SetCondition(s.retcon)
	e1:SetOperation(s.retop)
	-- 向自己注册在当前回合结束阶段归还被暂时除外怪兽的连续效果
	Duel.RegisterEffect(e1,tp)
end
-- 定义归还筛查过滤函数：匹配flag标签等于本次FieldID的怪兽
function s.retfilter(c,fid)
	return c:GetFlagEffectLabel(id)==fid
end
-- 定义结束阶段归还效果的触发条件：若已无符合标记的怪兽待归还，则释放卡片组并重置效果返回false
function s.retcon(e,tp,eg,ep,ev,re,r,rp)
	if not e:GetLabelObject():IsExists(s.retfilter,1,nil,e:GetLabel()) then
		e:GetLabelObject():DeleteGroup()
		e:Reset()
		return false
	end
	return true
end
-- 定义结束阶段归还效果的处理逻辑：按回合玩家顺序，将各自此前控制的被除外怪兽返回场上（若同时有2只以上且空位只有1个则由原控制者选择先放回哪只）
function s.retop(e,tp,eg,ep,ev,re,r,rp)
	local fid=e:GetLabel()
	local g=e:GetLabelObject():Filter(s.retfilter,nil,fid)
	if #g<=0 then return end
	-- 播放本卡的效果发动动画提示
	Duel.Hint(HINT_CARD,0,id)
	-- 使用aux.TurnPlayers()按当前回合玩家优先的顺序依次遍历双方玩家
	for p in aux.TurnPlayers() do
		local tg=g:Filter(Card.IsPreviousControler,nil,p)
		-- 获取该玩家当前的可用怪兽区空位数量
		local ft=Duel.GetLocationCount(p,LOCATION_MZONE)
		if #tg>1 and ft==1 then
			-- 向该玩家发送选择要放回场上卡片的提示信息
			Duel.Hint(HINT_SELECTMSG,p,HINTMSG_TOFIELD)  --"请选择要放置到场上的卡"
			local sg=tg:Select(p,1,1,nil)
			-- 将该玩家选择的怪兽优先返回到其场上
			Duel.ReturnToField(sg:GetFirst())
			tg:Sub(sg)
		end
		-- 遍历该玩家剩余待归还的怪兽卡片组
		for tc in aux.Next(tg) do
			-- 将剩余怪兽返回到场上
			Duel.ReturnToField(tc)
		end
	end
	e:GetLabelObject():DeleteGroup()
end
